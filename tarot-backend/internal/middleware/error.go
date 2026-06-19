package middleware

import (
	"errors"
	"log/slog"

	"github.com/gofiber/fiber/v2"

	"github.com/kittikun/tarot-backend/internal/domain"
	"github.com/kittikun/tarot-backend/internal/pkg/response"
)

// ErrorHandler is Fiber's central error handler. It maps domain errors and
// Fiber errors to the uniform JSON error envelope.
func ErrorHandler(c *fiber.Ctx, err error) error {
	// Domain errors -> mapped status + code.
	if de, ok := domain.AsDomain(err); ok {
		status := statusForCode(de.Code)
		if status >= 500 {
			slog.Error("request failed", "path", c.Path(), "error", de.Error())
		}
		return response.Fail(c, status, string(de.Code), de.Message)
	}

	// Fiber's own errors (e.g. 404 route not found).
	var fe *fiber.Error
	if errors.As(err, &fe) {
		return response.Fail(c, fe.Code, "HTTP_ERROR", fe.Message)
	}

	slog.Error("unhandled error", "path", c.Path(), "error", err.Error())
	return response.Fail(c, fiber.StatusInternalServerError, string(domain.CodeInternal), "internal server error")
}

func statusForCode(code domain.Code) int {
	switch code {
	case domain.CodeValidation:
		return fiber.StatusUnprocessableEntity
	case domain.CodeNotFound:
		return fiber.StatusNotFound
	case domain.CodeUnauthorized:
		return fiber.StatusUnauthorized
	case domain.CodeConflict:
		return fiber.StatusConflict
	default:
		return fiber.StatusInternalServerError
	}
}
