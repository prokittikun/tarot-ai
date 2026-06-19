// Package redis holds Redis-backed caching for daily tarot.
package redis

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/redis/go-redis/v9"
)

// NewClient opens a Redis client from a URL (redis://...) and pings it.
func NewClient(ctx context.Context, url string) (*redis.Client, error) {
	opt, err := redis.ParseURL(url)
	if err != nil {
		return nil, fmt.Errorf("parse redis url: %w", err)
	}
	c := redis.NewClient(opt)
	pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	if err := c.Ping(pingCtx).Err(); err != nil {
		return nil, fmt.Errorf("ping redis: %w", err)
	}
	return c, nil
}

// ErrCacheMiss is returned when a key is absent.
var ErrCacheMiss = errors.New("cache miss")

// DailyCache stores the shared daily card payload, keyed by date.
type DailyCache struct {
	client *redis.Client
}

// NewDailyCache builds a DailyCache.
func NewDailyCache(client *redis.Client) *DailyCache { return &DailyCache{client: client} }

func key(date string) string { return "daily:tarot:" + date }

// Get returns the cached JSON payload for the date, or ErrCacheMiss.
func (d *DailyCache) Get(ctx context.Context, date string, dst any) error {
	b, err := d.client.Get(ctx, key(date)).Bytes()
	if err != nil {
		if errors.Is(err, redis.Nil) {
			return ErrCacheMiss
		}
		return err
	}
	return json.Unmarshal(b, dst)
}

// Set caches the payload for the date with TTL until the next local midnight.
func (d *DailyCache) Set(ctx context.Context, date string, val any) error {
	b, err := json.Marshal(val)
	if err != nil {
		return err
	}
	return d.client.Set(ctx, key(date), b, ttlUntilMidnight()).Err()
}

func ttlUntilMidnight() time.Duration {
	now := time.Now()
	next := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location()).Add(24 * time.Hour)
	return time.Until(next)
}
