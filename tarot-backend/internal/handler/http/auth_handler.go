package http

import (
	"github.com/gofiber/fiber/v2"

	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/middleware"
	"github.com/kittikun/tarot-backend/internal/pkg/response"
	"github.com/kittikun/tarot-backend/internal/service"
)

// AuthHandler exposes auth endpoints.
type AuthHandler struct {
	svc       *service.AuthService
	validator *middleware.Validator
}

// NewAuthHandler builds an AuthHandler.
func NewAuthHandler(svc *service.AuthService, v *middleware.Validator) *AuthHandler {
	return &AuthHandler{svc: svc, validator: v}
}

// Register godoc
// @Summary      Register a new account
// @Tags         auth
// @Accept       json
// @Produce      json
// @Param        body  body      RegisterRequest  true  "registration"
// @Success      201   {object}  response.SuccessResponse{data=AuthResponse}
// @Failure      409   {object}  response.ErrorResponse
// @Failure      422   {object}  response.ErrorResponse
// @Router       /auth/register [post]
func (h *AuthHandler) Register(c *fiber.Ctx) error {
	var req RegisterRequest
	if err := c.BodyParser(&req); err != nil {
		return domain.NewError(domain.CodeValidation, "invalid request body", nil)
	}
	if msg := h.validator.Struct(req); msg != "" {
		return domain.NewError(domain.CodeValidation, msg, nil)
	}
	res, err := h.svc.Register(c.Context(), req.Email, req.Password, req.Name)
	if err != nil {
		return err
	}
	return response.Created(c, toAuthResponse(res))
}

// Login godoc
// @Summary      Log in
// @Tags         auth
// @Accept       json
// @Produce      json
// @Param        body  body      LoginRequest  true  "credentials"
// @Success      200   {object}  response.SuccessResponse{data=AuthResponse}
// @Failure      401   {object}  response.ErrorResponse
// @Failure      422   {object}  response.ErrorResponse
// @Router       /auth/login [post]
func (h *AuthHandler) Login(c *fiber.Ctx) error {
	var req LoginRequest
	if err := c.BodyParser(&req); err != nil {
		return domain.NewError(domain.CodeValidation, "invalid request body", nil)
	}
	if msg := h.validator.Struct(req); msg != "" {
		return domain.NewError(domain.CodeValidation, msg, nil)
	}
	res, err := h.svc.Login(c.Context(), req.Email, req.Password)
	if err != nil {
		return err
	}
	return response.OK(c, toAuthResponse(res))
}
