package domain

import (
	"context"
	"time"
)

// Card is a Major Arcana tarot card (id 0..21).
type Card struct {
	ID              int       `json:"id"`
	NameEN          string    `json:"name_en"`
	NameTH          string    `json:"name_th"`
	Arcana          string    `json:"arcana"`
	UprightMeaning  string    `json:"upright_meaning"`
	ReversedMeaning string    `json:"reversed_meaning"`
	ImageKey        string    `json:"image_key"`
	CreatedAt       time.Time `json:"created_at"`
}

// CardRepository retrieves tarot cards.
type CardRepository interface {
	List(ctx context.Context) ([]Card, error)
	GetByID(ctx context.Context, id int) (*Card, error)
}
