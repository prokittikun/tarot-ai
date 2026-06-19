package postgres

import (
	"context"
	"errors"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/kittikun/tarot-backend/internal/domain"
)

// CardRepo is a PostgreSQL domain.CardRepository.
type CardRepo struct {
	pool *pgxpool.Pool
}

// NewCardRepo builds a CardRepo.
func NewCardRepo(pool *pgxpool.Pool) *CardRepo { return &CardRepo{pool: pool} }

const cardCols = `id, name_en, name_th, arcana, upright_meaning, reversed_meaning, image_key, created_at`

func scanCard(row pgx.Row) (domain.Card, error) {
	var c domain.Card
	err := row.Scan(&c.ID, &c.NameEN, &c.NameTH, &c.Arcana,
		&c.UprightMeaning, &c.ReversedMeaning, &c.ImageKey, &c.CreatedAt)
	return c, err
}

// List returns all cards ordered by id.
func (r *CardRepo) List(ctx context.Context) ([]domain.Card, error) {
	rows, err := r.pool.Query(ctx, `SELECT `+cardCols+` FROM tarot_cards ORDER BY id`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var cards []domain.Card
	for rows.Next() {
		c, err := scanCard(rows)
		if err != nil {
			return nil, err
		}
		cards = append(cards, c)
	}
	return cards, rows.Err()
}

// GetByID returns one card.
func (r *CardRepo) GetByID(ctx context.Context, id int) (*domain.Card, error) {
	row := r.pool.QueryRow(ctx, `SELECT `+cardCols+` FROM tarot_cards WHERE id = $1`, id)
	c, err := scanCard(row)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.NewError(domain.CodeNotFound, "card not found", nil)
		}
		return nil, err
	}
	return &c, nil
}
