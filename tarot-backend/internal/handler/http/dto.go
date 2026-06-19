// Package http holds Fiber HTTP handlers (controllers) and DTOs.
package http

import (
	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/service"
)

// --- Requests ---

// RegisterRequest is the POST /auth/register body.
type RegisterRequest struct {
	Email    string `json:"email" validate:"required,email" example:"user@example.com"`
	Password string `json:"password" validate:"required,min=6,max=72" example:"secret123"`
	Name     string `json:"name" validate:"required,min=1,max=80" example:"Somchai"`
}

// LoginRequest is the POST /auth/login body.
type LoginRequest struct {
	Email    string `json:"email" validate:"required,email" example:"user@example.com"`
	Password string `json:"password" validate:"required" example:"secret123"`
}

// ReadRequest is the POST /tarot/read body.
type ReadRequest struct {
	Question string `json:"question" validate:"required,min=3,max=300" example:"ความรักของฉันจะเป็นอย่างไร"`
	Category string `json:"category" validate:"required,oneof=love career finance health" example:"love"`
}

// --- Responses ---

// UserResponse is the public user shape.
type UserResponse struct {
	ID        string `json:"id"`
	Email     string `json:"email"`
	Name      string `json:"name"`
	CreatedAt string `json:"created_at"`
}

// AuthResponse is returned by register/login.
type AuthResponse struct {
	Token string       `json:"token"`
	User  UserResponse `json:"user"`
}

func toUserResponse(u *domain.User) UserResponse {
	return UserResponse{
		ID:        u.ID.String(),
		Email:     u.Email,
		Name:      u.Name,
		CreatedAt: u.CreatedAt.Format("2006-01-02T15:04:05Z07:00"),
	}
}

func toAuthResponse(r *service.AuthResult) AuthResponse {
	return AuthResponse{Token: r.Token, User: toUserResponse(r.User)}
}
