package domain

import (
	"context"
	"time"

	"github.com/google/uuid"
)

// Category is the question domain for a reading.
type Category string

const (
	CategoryLove    Category = "love"
	CategoryCareer  Category = "career"
	CategoryFinance Category = "finance"
	CategoryHealth  Category = "health"
)

// ValidCategory reports whether c is a known category.
func ValidCategory(c Category) bool {
	switch c {
	case CategoryLove, CategoryCareer, CategoryFinance, CategoryHealth:
		return true
	default:
		return false
	}
}

// Interpretation is the structured tarot reading produced by Gemini.
type Interpretation struct {
	OverallReading string `json:"overall_reading"`
	Opportunities  string `json:"opportunities"`
	Risks          string `json:"risks"`
	Advice         string `json:"advice"`
	LuckyColor     string `json:"lucky_color"`
	LuckyNumber    string `json:"lucky_number"`
}

// DrawnCard is a card within a reading, with orientation and board position.
type DrawnCard struct {
	Card       Card `json:"card"`
	Position   int  `json:"position"` // 1..3
	IsReversed bool `json:"is_reversed"`
}

// Reading is a complete tarot reading with its drawn cards and interpretation.
type Reading struct {
	ID        uuid.UUID   `json:"id"`
	UserID    uuid.UUID   `json:"user_id"`
	Question  string      `json:"question"`
	Category  Category    `json:"category"`
	Cards     []DrawnCard `json:"cards"`
	Interpretation
	CreatedAt time.Time `json:"created_at"`
}

// ReadingRepository persists and retrieves readings.
type ReadingRepository interface {
	Create(ctx context.Context, r *Reading) error
	ListByUser(ctx context.Context, userID uuid.UUID, limit, offset int) ([]Reading, error)
	GetByID(ctx context.Context, id, userID uuid.UUID) (*Reading, error)
}
