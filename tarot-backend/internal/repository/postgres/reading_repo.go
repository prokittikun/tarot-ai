package postgres

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/kittikun/tarot-backend/internal/domain"
)

// ReadingRepo is a PostgreSQL domain.ReadingRepository.
type ReadingRepo struct {
	pool *pgxpool.Pool
}

// NewReadingRepo builds a ReadingRepo.
func NewReadingRepo(pool *pgxpool.Pool) *ReadingRepo { return &ReadingRepo{pool: pool} }

// Create inserts a reading and its cards atomically in a transaction.
func (r *ReadingRepo) Create(ctx context.Context, rd *domain.Reading) error {
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx) // no-op after commit

	const insReading = `
		INSERT INTO tarot_readings
			(id, user_id, question, category, overall_reading, opportunities,
			 risks, advice, lucky_color, lucky_number)
		VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)
		RETURNING created_at`
	err = tx.QueryRow(ctx, insReading,
		rd.ID, rd.UserID, rd.Question, rd.Category,
		rd.OverallReading, rd.Opportunities, rd.Risks, rd.Advice,
		rd.LuckyColor, rd.LuckyNumber,
	).Scan(&rd.CreatedAt)
	if err != nil {
		return fmt.Errorf("insert reading: %w", err)
	}

	const insCard = `
		INSERT INTO reading_cards (id, reading_id, card_id, position, is_reversed)
		VALUES ($1,$2,$3,$4,$5)`
	for _, dc := range rd.Cards {
		if _, err := tx.Exec(ctx, insCard,
			uuid.New(), rd.ID, dc.Card.ID, dc.Position, dc.IsReversed,
		); err != nil {
			return fmt.Errorf("insert reading_card: %w", err)
		}
	}
	return tx.Commit(ctx)
}

// ListByUser returns a user's readings (with cards) newest first, paginated.
func (r *ReadingRepo) ListByUser(ctx context.Context, userID uuid.UUID, limit, offset int) ([]domain.Reading, error) {
	const q = `
		SELECT id, user_id, question, category, overall_reading, opportunities,
		       risks, advice, lucky_color, lucky_number, created_at
		FROM tarot_readings
		WHERE user_id = $1
		ORDER BY created_at DESC
		LIMIT $2 OFFSET $3`
	rows, err := r.pool.Query(ctx, q, userID, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var readings []domain.Reading
	var ids []uuid.UUID
	for rows.Next() {
		rd, err := scanReading(rows)
		if err != nil {
			return nil, err
		}
		readings = append(readings, rd)
		ids = append(ids, rd.ID)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	if len(readings) == 0 {
		return readings, nil
	}

	cardsByReading, err := r.loadCards(ctx, ids)
	if err != nil {
		return nil, err
	}
	for i := range readings {
		readings[i].Cards = cardsByReading[readings[i].ID]
	}
	return readings, nil
}

// GetByID returns one reading (scoped to its owner) with its cards.
func (r *ReadingRepo) GetByID(ctx context.Context, id, userID uuid.UUID) (*domain.Reading, error) {
	const q = `
		SELECT id, user_id, question, category, overall_reading, opportunities,
		       risks, advice, lucky_color, lucky_number, created_at
		FROM tarot_readings
		WHERE id = $1 AND user_id = $2`
	rd, err := scanReading(r.pool.QueryRow(ctx, q, id, userID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrReadingNotFound
		}
		return nil, err
	}
	byReading, err := r.loadCards(ctx, []uuid.UUID{id})
	if err != nil {
		return nil, err
	}
	rd.Cards = byReading[id]
	return &rd, nil
}

// loadCards fetches drawn cards (joined with card data) for the given readings.
func (r *ReadingRepo) loadCards(ctx context.Context, readingIDs []uuid.UUID) (map[uuid.UUID][]domain.DrawnCard, error) {
	const q = `
		SELECT rc.reading_id, rc.position, rc.is_reversed,
		       c.id, c.name_en, c.name_th, c.arcana, c.upright_meaning,
		       c.reversed_meaning, c.image_key, c.created_at
		FROM reading_cards rc
		JOIN tarot_cards c ON c.id = rc.card_id
		WHERE rc.reading_id = ANY($1)
		ORDER BY rc.reading_id, rc.position`
	rows, err := r.pool.Query(ctx, q, readingIDs)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make(map[uuid.UUID][]domain.DrawnCard)
	for rows.Next() {
		var rid uuid.UUID
		var dc domain.DrawnCard
		var c domain.Card
		if err := rows.Scan(&rid, &dc.Position, &dc.IsReversed,
			&c.ID, &c.NameEN, &c.NameTH, &c.Arcana, &c.UprightMeaning,
			&c.ReversedMeaning, &c.ImageKey, &c.CreatedAt); err != nil {
			return nil, err
		}
		dc.Card = c
		out[rid] = append(out[rid], dc)
	}
	return out, rows.Err()
}

func scanReading(row pgx.Row) (domain.Reading, error) {
	var rd domain.Reading
	err := row.Scan(
		&rd.ID, &rd.UserID, &rd.Question, &rd.Category,
		&rd.OverallReading, &rd.Opportunities, &rd.Risks, &rd.Advice,
		&rd.LuckyColor, &rd.LuckyNumber, &rd.CreatedAt,
	)
	return rd, err
}
