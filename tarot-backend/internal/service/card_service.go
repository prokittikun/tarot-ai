package service

import (
	"context"

	"github.com/kittikun/tarot-backend/internal/domain"
)

// CardService lists tarot cards.
type CardService struct {
	cards domain.CardRepository
}

// NewCardService builds a CardService.
func NewCardService(cards domain.CardRepository) *CardService {
	return &CardService{cards: cards}
}

// List returns all cards.
func (s *CardService) List(ctx context.Context) ([]domain.Card, error) {
	return s.cards.List(ctx)
}
