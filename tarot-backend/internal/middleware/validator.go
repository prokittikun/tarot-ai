// Package middleware holds Fiber middleware and shared request helpers.
package middleware

import (
	"strings"

	"github.com/go-playground/validator/v10"
)

// Validator wraps go-playground/validator with friendly messages.
type Validator struct {
	v *validator.Validate
}

// NewValidator builds a Validator.
func NewValidator() *Validator {
	return &Validator{v: validator.New()}
}

// Struct validates s, returning a single combined human-readable message.
func (val *Validator) Struct(s any) string {
	err := val.v.Struct(s)
	if err == nil {
		return ""
	}
	var msgs []string
	for _, fe := range err.(validator.ValidationErrors) {
		msgs = append(msgs, fieldMsg(fe))
	}
	return strings.Join(msgs, "; ")
}

func fieldMsg(fe validator.FieldError) string {
	f := strings.ToLower(fe.Field())
	switch fe.Tag() {
	case "required":
		return f + " is required"
	case "email":
		return f + " must be a valid email"
	case "min":
		return f + " must be at least " + fe.Param() + " characters"
	case "max":
		return f + " must be at most " + fe.Param() + " characters"
	case "oneof":
		return f + " must be one of: " + fe.Param()
	default:
		return f + " is invalid"
	}
}
