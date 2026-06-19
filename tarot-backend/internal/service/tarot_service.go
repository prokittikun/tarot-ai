package service

import (
	"context"
	"crypto/rand"
	"math/big"

	"github.com/google/uuid"

	"github.com/kittikun/tarot-backend/internal/domain"
)

// Interpreter produces a structured reading from drawn cards (Gemini-backed).
type Interpreter interface {
	Interpret(ctx context.Context, question string, category domain.Category, cards []domain.DrawnCard) (*domain.Interpretation, error)
}

// TarotService draws cards, gets an interpretation, and stores readings.
type TarotService struct {
	cards    domain.CardRepository
	readings domain.ReadingRepository
	llm      Interpreter
}

// NewTarotService builds a TarotService.
func NewTarotService(cards domain.CardRepository, readings domain.ReadingRepository, llm Interpreter) *TarotService {
	return &TarotService{cards: cards, readings: readings, llm: llm}
}

const drawCount = 3

// Read draws 3 cards, interprets them, persists, and returns the reading.
func (s *TarotService) Read(ctx context.Context, userID uuid.UUID, question string, category domain.Category) (*domain.Reading, error) {
	if !domain.ValidCategory(category) {
		return nil, domain.NewError(domain.CodeValidation, "invalid category", nil)
	}

	all, err := s.cards.List(ctx)
	if err != nil {
		return nil, err
	}
	if len(all) < drawCount {
		return nil, domain.NewError(domain.CodeInternal, "card deck not seeded", nil)
	}

	drawn, err := drawCards(all, drawCount)
	if err != nil {
		return nil, err
	}

	interp, err := s.llm.Interpret(ctx, question, category, drawn)
	if err != nil {
		return nil, err
	}

	reading := &domain.Reading{
		ID:             uuid.New(),
		UserID:         userID,
		Question:       question,
		Category:       category,
		Cards:          drawn,
		Interpretation: *interp,
	}
	if err := s.readings.Create(ctx, reading); err != nil {
		return nil, err
	}
	return reading, nil
}

// History returns a user's past readings, paginated.
func (s *TarotService) History(ctx context.Context, userID uuid.UUID, limit, offset int) ([]domain.Reading, error) {
	if limit <= 0 || limit > 100 {
		limit = 20
	}
	if offset < 0 {
		offset = 0
	}
	return s.readings.ListByUser(ctx, userID, limit, offset)
}

// Detail returns a single reading owned by the user.
func (s *TarotService) Detail(ctx context.Context, id, userID uuid.UUID) (*domain.Reading, error) {
	return s.readings.GetByID(ctx, id, userID)
}

// drawCards picks n distinct cards at random, each randomly upright/reversed,
// using crypto/rand for unbiased selection.
func drawCards(deck []domain.Card, n int) ([]domain.DrawnCard, error) {
	pool := make([]domain.Card, len(deck))
	copy(pool, deck)

	out := make([]domain.DrawnCard, 0, n)
	for i := 0; i < n; i++ {
		idx, err := randInt(len(pool))
		if err != nil {
			return nil, err
		}
		card := pool[idx]
		pool = append(pool[:idx], pool[idx+1:]...) // remove to keep distinct

		reversed, err := randBool()
		if err != nil {
			return nil, err
		}
		out = append(out, domain.DrawnCard{
			Card:       card,
			Position:   i + 1,
			IsReversed: reversed,
		})
	}
	return out, nil
}

func randInt(max int) (int, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(int64(max)))
	if err != nil {
		return 0, err
	}
	return int(n.Int64()), nil
}

func randBool() (bool, error) {
	n, err := randInt(2)
	return n == 1, err
}
