package middleware

import (
	"strings"

	"github.com/gofiber/fiber/v2"
	"github.com/google/uuid"

	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/pkg/jwt"
)

const userIDLocal = "user_id"

// Auth requires a valid Bearer token; it stores the user id in locals.
func Auth(jwtMgr *jwt.Manager) fiber.Handler {
	return func(c *fiber.Ctx) error {
		id, err := extractUser(c, jwtMgr)
		if err != nil {
			return domain.ErrUnauthorized
		}
		c.Locals(userIDLocal, id)
		return c.Next()
	}
}

// OptionalAuth attaches the user id if a valid token is present, else proceeds.
func OptionalAuth(jwtMgr *jwt.Manager) fiber.Handler {
	return func(c *fiber.Ctx) error {
		if id, err := extractUser(c, jwtMgr); err == nil {
			c.Locals(userIDLocal, id)
		}
		return c.Next()
	}
}

func extractUser(c *fiber.Ctx, jwtMgr *jwt.Manager) (uuid.UUID, error) {
	h := c.Get("Authorization")
	if h == "" || !strings.HasPrefix(h, "Bearer ") {
		return uuid.Nil, domain.ErrUnauthorized
	}
	token := strings.TrimPrefix(h, "Bearer ")
	return jwtMgr.Verify(token)
}

// UserID returns the authenticated user id from locals.
func UserID(c *fiber.Ctx) (uuid.UUID, bool) {
	v, ok := c.Locals(userIDLocal).(uuid.UUID)
	return v, ok
}
