package nepalsambat

import (
	"encoding/json"
	"os"
	"strconv"
	"strings"
	"testing"
)

func TestGoldenDates(t *testing.T) {
	raw, err := os.ReadFile("../test/fixtures/golden_dates.json")
	if err != nil {
		t.Fatal(err)
	}
	var rows []map[string]any
	if err := json.Unmarshal(raw, &rows); err != nil {
		t.Fatal(err)
	}
	for _, row := range rows {
		gregorian := row["gregorian"].(string)
		parts := strings.Split(gregorian, "-")
		year, _ := strconv.Atoi(parts[0])
		month, _ := strconv.Atoi(parts[1])
		day, _ := strconv.Atoi(parts[2])
		date := FromGregorian(year, month, day)
		eq(t, gregorian, row, "year", date.Year)
		eq(t, gregorian, row, "month", date.Month)
		eq(t, gregorian, row, "month_name", date.MonthName)
		eq(t, gregorian, row, "month_type", date.MonthType)
		eq(t, gregorian, row, "paksha", date.Paksha)
		eq(t, gregorian, row, "tithi", date.Tithi)
		eq(t, gregorian, row, "tithi_name", date.TithiName)
		eq(t, gregorian, row, "tithi_type", date.TithiType)
		eq(t, gregorian, row, "weekday", date.Weekday)
		eq(t, gregorian, row, "skipped_month_name", date.SkippedMonthName)
		eq(t, gregorian, row, "anala", date.Anala)
		eq(t, gregorian, row, "nhanla", date.Nhanla)
	}
}

func eq(t *testing.T, when string, row map[string]any, key string, got any) {
	t.Helper()
	want, ok := row[key]
	if !ok {
		return
	}
	switch value := want.(type) {
	case float64:
		if got != int(value) {
			t.Errorf("%s %s: got %v, want %v", when, key, got, int(value))
		}
	default:
		if got != want {
			t.Errorf("%s %s: got %v, want %v", when, key, got, want)
		}
	}
}
