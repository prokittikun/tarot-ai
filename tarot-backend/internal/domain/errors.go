package domain

import "errors"

// Code classifies a domain error so the HTTP layer can map it to a status code.
type Code string

const (
	CodeValidation   Code = "VALIDATION"
	CodeNotFound     Code = "NOT_FOUND"
	CodeUnauthorized Code = "UNAUTHORIZED"
	CodeConflict     Code = "CONFLICT"
	CodeInternal     Code = "INTERNAL"
)

// Error is a domain-level error carrying a Code and a human message.
type Error struct {
	Code    Code
	Message string
	err     error // wrapped cause, optional
}

func (e *Error) Error() string {
	if e.err != nil {
		return e.Message + ": " + e.err.Error()
	}
	return e.Message
}

func (e *Error) Unwrap() error { return e.err }

// NewError builds a domain Error with an optional wrapped cause.
func NewError(code Code, msg string, cause error) *Error {
	return &Error{Code: code, Message: msg, err: cause}
}

// Sentinel constructors for common cases.
var (
	ErrInvalidCredentials = NewError(CodeUnauthorized, "invalid email or password", nil)
	ErrEmailTaken         = NewError(CodeConflict, "email already registered", nil)
	ErrUserNotFound       = NewError(CodeNotFound, "user not found", nil)
	ErrReadingNotFound    = NewError(CodeNotFound, "reading not found", nil)
	ErrUnauthorized       = NewError(CodeUnauthorized, "unauthorized", nil)
)

// AsDomain extracts a *Error from err if present.
func AsDomain(err error) (*Error, bool) {
	var de *Error
	if errors.As(err, &de) {
		return de, true
	}
	return nil, false
}
