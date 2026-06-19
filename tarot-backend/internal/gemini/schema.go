package gemini

// schema is a minimal OpenAPI-subset JSON schema accepted by Gemini's
// responseSchema field.
type schema struct {
	Type       string            `json:"type"`
	Properties map[string]schema `json:"properties,omitempty"`
	Required   []string          `json:"required,omitempty"`
}

func str() schema { return schema{Type: "STRING"} }

// interpretationSchema constrains the reading output to the required fields.
func interpretationSchema() schema {
	return schema{
		Type: "OBJECT",
		Properties: map[string]schema{
			"overall_reading": str(),
			"opportunities":   str(),
			"risks":           str(),
			"advice":          str(),
			"lucky_color":     str(),
			"lucky_number":    str(),
		},
		Required: []string{
			"overall_reading", "opportunities", "risks",
			"advice", "lucky_color", "lucky_number",
		},
	}
}

// dailySchema constrains the daily-message output.
func dailySchema() schema {
	return schema{
		Type: "OBJECT",
		Properties: map[string]schema{
			"message":      str(),
			"lucky_color":  str(),
			"lucky_number": str(),
		},
		Required: []string{"message", "lucky_color", "lucky_number"},
	}
}
