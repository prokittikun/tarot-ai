// Package service contains the application's business logic layer.
package service

import (
	"context"
	"strings"

	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"

	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/pkg/jwt"
)

// AuthService handles registration and login.
type AuthService struct {
	users domain.UserRepository
	jwt   *jwt.Manager
}

// NewAuthService builds an AuthService.
func NewAuthService(users domain.UserRepository, jwtMgr *jwt.Manager) *AuthService {
	return &AuthService{users: users, jwt: jwtMgr}
}

// AuthResult bundles a user with a freshly issued token.
type AuthResult struct {
	User  *domain.User
	Token string
}

// Register creates a new account and returns the user plus a token.
func (s *AuthService) Register(ctx context.Context, email, password, name string) (*AuthResult, error) {
	email = strings.ToLower(strings.TrimSpace(email))

	hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		return nil, domain.NewError(domain.CodeInternal, "failed to hash password", err)
	}

	u := &domain.User{
		ID:           uuid.New(),
		Email:        email,
		Name:         strings.TrimSpace(name),
		PasswordHash: string(hash),
	}
	if err := s.users.Create(ctx, u); err != nil {
		return nil, err // ErrEmailTaken surfaces through repo
	}
	return s.issue(u)
}

// Login verifies credentials and returns the user plus a token.
func (s *AuthService) Login(ctx context.Context, email, password string) (*AuthResult, error) {
	email = strings.ToLower(strings.TrimSpace(email))

	u, err := s.users.GetByEmail(ctx, email)
	if err != nil {
		// Mask "not found" as invalid-credentials to avoid user enumeration.
		if de, ok := domain.AsDomain(err); ok && de.Code == domain.CodeNotFound {
			return nil, domain.ErrInvalidCredentials
		}
		return nil, err
	}
	if bcrypt.CompareHashAndPassword([]byte(u.PasswordHash), []byte(password)) != nil {
		return nil, domain.ErrInvalidCredentials
	}
	return s.issue(u)
}

func (s *AuthService) issue(u *domain.User) (*AuthResult, error) {
	token, err := s.jwt.Generate(u.ID)
	if err != nil {
		return nil, domain.NewError(domain.CodeInternal, "failed to issue token", err)
	}
	return &AuthResult{User: u, Token: token}, nil
}
