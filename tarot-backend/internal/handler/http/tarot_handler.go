package http

import (
	"strconv"

	"github.com/gofiber/fiber/v2"
	"github.com/google/uuid"

	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/middleware"
	"github.com/kittikun/tarot-backend/internal/pkg/response"
	"github.com/kittikun/tarot-backend/internal/service"
)

// TarotHandler exposes reading/daily/history endpoints.
type TarotHandler struct {
	tarot     *service.TarotService
	daily     *service.DailyService
	validator *middleware.Validator
}

// NewTarotHandler builds a TarotHandler.
func NewTarotHandler(t *service.TarotService, d *service.DailyService, v *middleware.Validator) *TarotHandler {
	return &TarotHandler{tarot: t, daily: d, validator: v}
}

// Read godoc
// @Summary      Draw 3 cards and get an AI tarot reading
// @Tags         tarot
// @Security     BearerAuth
// @Accept       json
// @Produce      json
// @Param        body  body      ReadRequest  true  "reading request"
// @Success      201   {object}  response.SuccessResponse
// @Failure      401   {object}  response.ErrorResponse
// @Failure      422   {object}  response.ErrorResponse
// @Router       /tarot/read [post]
func (h *TarotHandler) Read(c *fiber.Ctx) error {
	userID, ok := middleware.UserID(c)
	if !ok {
		return domain.ErrUnauthorized
	}
	var req ReadRequest
	if err := c.BodyParser(&req); err != nil {
		return domain.NewError(domain.CodeValidation, "invalid request body", nil)
	}
	if msg := h.validator.Struct(req); msg != "" {
		return domain.NewError(domain.CodeValidation, msg, nil)
	}
	reading, err := h.tarot.Read(c.Context(), userID, req.Question, domain.Category(req.Category))
	if err != nil {
		return err
	}
	return response.Created(c, reading)
}

// Daily godoc
// @Summary      Get today's shared daily card
// @Tags         tarot
// @Produce      json
// @Success      200  {object}  response.SuccessResponse
// @Router       /tarot/daily [get]
func (h *TarotHandler) Daily(c *fiber.Ctx) error {
	daily, err := h.daily.Today(c.Context())
	if err != nil {
		return err
	}
	return response.OK(c, daily)
}

// History godoc
// @Summary      List the current user's past readings
// @Tags         tarot
// @Security     BearerAuth
// @Produce      json
// @Param        limit   query     int  false  "page size (default 20)"
// @Param        offset  query     int  false  "offset (default 0)"
// @Success      200  {object}  response.SuccessResponse
// @Failure      401  {object}  response.ErrorResponse
// @Router       /tarot/history [get]
func (h *TarotHandler) History(c *fiber.Ctx) error {
	userID, ok := middleware.UserID(c)
	if !ok {
		return domain.ErrUnauthorized
	}
	limit, _ := strconv.Atoi(c.Query("limit", "20"))
	offset, _ := strconv.Atoi(c.Query("offset", "0"))

	readings, err := h.tarot.History(c.Context(), userID, limit, offset)
	if err != nil {
		return err
	}
	return response.OK(c, readings)
}

// Detail godoc
// @Summary      Get a single reading by id
// @Tags         tarot
// @Security     BearerAuth
// @Produce      json
// @Param        id   path      string  true  "reading id"
// @Success      200  {object}  response.SuccessResponse
// @Failure      401  {object}  response.ErrorResponse
// @Failure      404  {object}  response.ErrorResponse
// @Router       /tarot/history/{id} [get]
func (h *TarotHandler) Detail(c *fiber.Ctx) error {
	userID, ok := middleware.UserID(c)
	if !ok {
		return domain.ErrUnauthorized
	}
	id, err := uuid.Parse(c.Params("id"))
	if err != nil {
		return domain.NewError(domain.CodeValidation, "invalid reading id", nil)
	}
	reading, err := h.tarot.Detail(c.Context(), id, userID)
	if err != nil {
		return err
	}
	return response.OK(c, reading)
}
