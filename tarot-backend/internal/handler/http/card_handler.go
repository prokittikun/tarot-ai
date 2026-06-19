package http

import (
	"github.com/gofiber/fiber/v2"

	"github.com/kittikun/tarot-backend/internal/pkg/response"
	"github.com/kittikun/tarot-backend/internal/service"
)

// CardHandler exposes the card catalogue.
type CardHandler struct {
	svc *service.CardService
}

// NewCardHandler builds a CardHandler.
func NewCardHandler(svc *service.CardService) *CardHandler {
	return &CardHandler{svc: svc}
}

// List godoc
// @Summary      List all tarot cards (Major Arcana)
// @Tags         cards
// @Produce      json
// @Success      200  {object}  response.SuccessResponse
// @Router       /cards [get]
func (h *CardHandler) List(c *fiber.Ctx) error {
	cards, err := h.svc.List(c.Context())
	if err != nil {
		return err
	}
	return response.OK(c, cards)
}
