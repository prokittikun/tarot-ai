// Package gemini integrates Google's Gemini API for tarot interpretation.
//
// When no API key is configured the client returns a deterministic Thai stub so
// the whole app runs offline; with a key it calls the REST generateContent
// endpoint using a JSON responseSchema for structured output.
package gemini

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"net/http"
	"time"

	"github.com/kittikun/tarot-backend/internal/domain"
)

const apiBase = "https://generativelanguage.googleapis.com/v1beta/models"

// Client calls the Gemini API (or returns stubs when unconfigured).
type Client struct {
	apiKey string
	model  string
	http   *http.Client
}

// NewClient builds a Gemini Client. An empty apiKey enables stub mode.
func NewClient(apiKey, model string) *Client {
	return &Client{
		apiKey: apiKey,
		model:  model,
		http:   &http.Client{Timeout: 30 * time.Second},
	}
}

// Enabled reports whether live Gemini calls are configured.
func (c *Client) Enabled() bool { return c.apiKey != "" }

// DailyMessage is the structured daily-card output.
type DailyMessage struct {
	Message     string `json:"message"`
	LuckyColor  string `json:"lucky_color"`
	LuckyNumber string `json:"lucky_number"`
}

// Interpret produces a structured reading for the question and drawn cards.
func (c *Client) Interpret(ctx context.Context, question string, category domain.Category, cards []domain.DrawnCard) (*domain.Interpretation, error) {
	if !c.Enabled() {
		return stubInterpretation(category, cards), nil
	}
	prompt := buildReadingPrompt(question, category, cards)
	var out domain.Interpretation
	if err := c.generate(ctx, prompt, interpretationSchema(), &out); err != nil {
		slog.Warn("gemini interpret failed, using stub", "error", err)
		return stubInterpretation(category, cards), nil
	}
	return &out, nil
}

// DailyMessageFor produces a short daily message for a single card.
func (c *Client) DailyMessageFor(ctx context.Context, card domain.Card, reversed bool) (*DailyMessage, error) {
	if !c.Enabled() {
		return stubDaily(card, reversed), nil
	}
	prompt := buildDailyPrompt(card, reversed)
	var out DailyMessage
	if err := c.generate(ctx, prompt, dailySchema(), &out); err != nil {
		slog.Warn("gemini daily failed, using stub", "error", err)
		return stubDaily(card, reversed), nil
	}
	return &out, nil
}

// --- REST plumbing ---

type genRequest struct {
	Contents         []genContent     `json:"contents"`
	GenerationConfig generationConfig `json:"generationConfig"`
}

type genContent struct {
	Parts []genPart `json:"parts"`
}

type genPart struct {
	Text string `json:"text"`
}

type generationConfig struct {
	ResponseMimeType string `json:"responseMimeType"`
	ResponseSchema   schema `json:"responseSchema"`
}

type genResponse struct {
	Candidates []struct {
		Content struct {
			Parts []struct {
				Text string `json:"text"`
			} `json:"parts"`
		} `json:"content"`
	} `json:"candidates"`
}

// generate calls generateContent and unmarshals the JSON text part into dst.
func (c *Client) generate(ctx context.Context, prompt string, sch schema, dst any) error {
	reqBody := genRequest{
		Contents: []genContent{{Parts: []genPart{{Text: prompt}}}},
		GenerationConfig: generationConfig{
			ResponseMimeType: "application/json",
			ResponseSchema:   sch,
		},
	}
	body, err := json.Marshal(reqBody)
	if err != nil {
		return err
	}

	url := fmt.Sprintf("%s/%s:generateContent?key=%s", apiBase, c.model, c.apiKey)
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, url, bytes.NewReader(body))
	if err != nil {
		return err
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := c.http.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		var buf bytes.Buffer
		_, _ = buf.ReadFrom(resp.Body)
		return fmt.Errorf("gemini status %d: %s", resp.StatusCode, buf.String())
	}

	var gr genResponse
	if err := json.NewDecoder(resp.Body).Decode(&gr); err != nil {
		return fmt.Errorf("decode gemini response: %w", err)
	}
	if len(gr.Candidates) == 0 || len(gr.Candidates[0].Content.Parts) == 0 {
		return fmt.Errorf("gemini returned no candidates")
	}
	text := gr.Candidates[0].Content.Parts[0].Text
	if err := json.Unmarshal([]byte(text), dst); err != nil {
		return fmt.Errorf("parse structured output: %w", err)
	}
	return nil
}
