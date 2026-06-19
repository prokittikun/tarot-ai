package gemini

import (
	"fmt"
	"strings"

	"github.com/kittikun/tarot-backend/internal/domain"
)

// luckyColors / luckyNumbers feed deterministic stub output.
var luckyColors = []string{"ม่วง", "ทอง", "เงิน", "ฟ้า", "เขียวมรกต", "แดงเลือดนก"}
var luckyNumbers = []string{"3", "7", "9", "11", "21", "22"}

// stubInterpretation returns a deterministic Thai reading without calling Gemini.
// Used when GEMINI_API_KEY is empty so the app is fully runnable offline.
func stubInterpretation(category domain.Category, cards []domain.DrawnCard) *domain.Interpretation {
	var names []string
	seed := int(category[0])
	for _, dc := range cards {
		orient := "ตั้งตรง"
		if dc.IsReversed {
			orient = "กลับหัว"
		}
		names = append(names, fmt.Sprintf("%s (%s)", dc.Card.NameTH, orient))
		seed += dc.Card.ID
	}
	cardList := strings.Join(names, ", ")
	catTH := categoryTH(category)

	return &domain.Interpretation{
		OverallReading: fmt.Sprintf("ไพ่ที่เปิดได้คือ %s สำหรับเรื่อง%s "+
			"ภาพรวมบ่งบอกถึงช่วงเวลาแห่งการเปลี่ยนแปลงและการเติบโต "+
			"จงเปิดใจรับสิ่งใหม่ที่กำลังเข้ามา", cardList, catTH),
		Opportunities: "มีโอกาสดีรออยู่ข้างหน้า หากกล้าตัดสินใจและลงมือทำอย่างจริงจัง " +
			"คนรอบข้างพร้อมสนับสนุนคุณ",
		Risks: "ระวังความลังเลและการคิดมากเกินไป อย่าปล่อยให้ความกลัว " +
			"ขัดขวางก้าวเดินของคุณ",
		Advice: "เชื่อมั่นในสัญชาตญาณของตนเอง วางแผนอย่างรอบคอบ " +
			"แล้วเดินหน้าด้วยความมั่นใจ",
		LuckyColor:  luckyColors[seed%len(luckyColors)],
		LuckyNumber: luckyNumbers[seed%len(luckyNumbers)],
	}
}

// stubDaily returns a deterministic Thai daily message.
func stubDaily(card domain.Card, reversed bool) *DailyMessage {
	orient := "ตั้งตรง"
	if reversed {
		orient = "กลับหัว"
	}
	return &DailyMessage{
		Message: fmt.Sprintf("ไพ่ประจำวันนี้คือ %s (%s) "+
			"วันนี้เป็นวันที่ดีในการเริ่มต้นสิ่งใหม่ จงก้าวไปข้างหน้าด้วยความหวัง",
			card.NameTH, orient),
		LuckyColor:  luckyColors[card.ID%len(luckyColors)],
		LuckyNumber: luckyNumbers[card.ID%len(luckyNumbers)],
	}
}

func categoryTH(c domain.Category) string {
	switch c {
	case domain.CategoryLove:
		return "ความรัก"
	case domain.CategoryCareer:
		return "การงาน"
	case domain.CategoryFinance:
		return "การเงิน"
	case domain.CategoryHealth:
		return "สุขภาพ"
	default:
		return "ทั่วไป"
	}
}
