package http

import (
	"github.com/gofiber/fiber/v2"
	"github.com/gofiber/swagger"

	"github.com/kittikun/tarot-backend/internal/middleware"
	"github.com/kittikun/tarot-backend/internal/pkg/jwt"
)

// Handlers bundles all HTTP handlers for route registration.
type Handlers struct {
	Auth  *AuthHandler
	Tarot *TarotHandler
	Card  *CardHandler
}

// Register wires all routes under /api/v1 plus health and swagger.
func Register(app *fiber.App, h *Handlers, jwtMgr *jwt.Manager) {
	app.Get("/health", func(c *fiber.Ctx) error {
		return c.JSON(fiber.Map{"status": "ok"})
	})
	app.Get("/swagger/*", swagger.HandlerDefault)

	v1 := app.Group("/api/v1")

	auth := v1.Group("/auth")
	auth.Post("/register", h.Auth.Register)
	auth.Post("/login", h.Auth.Login)

	v1.Get("/cards", h.Card.List)

	tarot := v1.Group("/tarot")
	// Public-ish: daily card, optional auth so it works logged-out.
	tarot.Get("/daily", middleware.OptionalAuth(jwtMgr), h.Tarot.Daily)
	// Protected: read + history require a valid token.
	tarot.Post("/read", middleware.Auth(jwtMgr), h.Tarot.Read)
	tarot.Get("/history", middleware.Auth(jwtMgr), h.Tarot.History)
	tarot.Get("/history/:id", middleware.Auth(jwtMgr), h.Tarot.Detail)
}
