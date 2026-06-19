package service

import (
	"context"
	"errors"
	"hash/fnv"
	"time"

	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/gemini"
	redisrepo "github.com/kittikun/tarot-backend/internal/repository/redis"
)

// DailyInterpreter produces a single-card daily message (Gemini-backed).
type DailyInterpreter interface {
	DailyMessageFor(ctx context.Context, card domain.Card, reversed bool) (*gemini.DailyMessage, error)
}

// DailyCache caches the daily payload by date.
type DailyCache interface {
	Get(ctx context.Context, date string, dst any) error
	Set(ctx context.Context, date string, val any) error
}

// DailyCard is the cached payload returned by GET /tarot/daily.
type DailyCard struct {
	Date        string      `json:"date"`
	Card        domain.Card `json:"card"`
	IsReversed  bool        `json:"is_reversed"`
	Message     string      `json:"message"`
	LuckyColor  string      `json:"lucky_color"`
	LuckyNumber string      `json:"lucky_number"`
}

// DailyService computes/caches the shared daily card.
type DailyService struct {
	cards domain.CardRepository
	cache DailyCache
	llm   DailyInterpreter
}

// NewDailyService builds a DailyService.
func NewDailyService(cards domain.CardRepository, cache DailyCache, llm DailyInterpreter) *DailyService {
	return &DailyService{cards: cards, cache: cache, llm: llm}
}

// Today returns today's card, identical for all users, cached in Redis.
func (s *DailyService) Today(ctx context.Context) (*DailyCard, error) {
	date := time.Now().Format("2006-01-02")

	var cached DailyCard
	err := s.cache.Get(ctx, date, &cached)
	if err == nil {
		return &cached, nil
	}
	if !errors.Is(err, redisrepo.ErrCacheMiss) {
		// Cache error: fall through and compute, but don't fail the request.
		_ = err
	}

	all, err := s.cards.List(ctx)
	if err != nil {
		return nil, err
	}
	if len(all) == 0 {
		return nil, domain.NewError(domain.CodeInternal, "card deck not seeded", nil)
	}

	// Deterministic pick from the date so every user gets the same card.
	h := fnv.New32a()
	_, _ = h.Write([]byte(date))
	seed := h.Sum32()
	card := all[int(seed)%len(all)]
	reversed := (seed>>16)%2 == 1

	msg, err := s.llm.DailyMessageFor(ctx, card, reversed)
	if err != nil {
		return nil, err
	}

	daily := &DailyCard{
		Date:        date,
		Card:        card,
		IsReversed:  reversed,
		Message:     msg.Message,
		LuckyColor:  msg.LuckyColor,
		LuckyNumber: msg.LuckyNumber,
	}
	_ = s.cache.Set(ctx, date, daily) // best-effort cache write
	return daily, nil
}
