package gemini

import (
	"fmt"
	"strings"

	"github.com/kittikun/tarot-backend/internal/domain"
)

// readingPromptTmpl is the tarot interpretation prompt. Output is constrained by
// a JSON responseSchema (see client.go), so the prompt only describes intent.
const readingPromptTmpl = `You are an experienced tarot reader.

Question:
%s

Category:
%s

Cards:
%s

Generate:
- Overall Reading
- Opportunities
- Risks
- Advice
- Lucky Color
- Lucky Number

Respond in Thai language.`

// buildReadingPrompt renders the reading prompt for a question and drawn cards.
func buildReadingPrompt(question string, category domain.Category, cards []domain.DrawnCard) string {
	var sb strings.Builder
	for _, dc := range cards {
		orient := "Upright"
		meaning := dc.Card.UprightMeaning
		if dc.IsReversed {
			orient = "Reversed"
			meaning = dc.Card.ReversedMeaning
		}
		fmt.Fprintf(&sb, "%d. %s (%s) — %s\n",
			dc.Position, dc.Card.NameEN, orient, meaning)
	}
	return fmt.Sprintf(readingPromptTmpl, question, category, strings.TrimRight(sb.String(), "\n"))
}

// dailyPromptTmpl asks for a short single-card daily message in Thai.
const dailyPromptTmpl = `You are an experienced tarot reader.

Today's card:
%s (%s) — %s

Write a short, uplifting daily tarot message in Thai (2-3 sentences),
plus a Lucky Color and a Lucky Number for the day.`

// buildDailyPrompt renders the daily-card prompt.
func buildDailyPrompt(card domain.Card, reversed bool) string {
	orient, meaning := "Upright", card.UprightMeaning
	if reversed {
		orient, meaning = "Reversed", card.ReversedMeaning
	}
	return fmt.Sprintf(dailyPromptTmpl, card.NameEN, orient, meaning)
}
