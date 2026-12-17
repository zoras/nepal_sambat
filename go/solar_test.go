package nepalsambat

import (
	"strings"
	"testing"
	"time"
)

func TestSolarAnchors(t *testing.T) {
	newYear := SolarFromGregorian(2026, 10, 20)
	assertSolar(t, newYear, "roman", "NS 1147 Kachhalā 1")
	if newYear.Month != 1 || newYear.Day != 1 || newYear.Weekday != "tuesday" {
		t.Fatalf("new year: %+v", newYear)
	}
	assertSolar(t, SolarFromGregorian(2026, 10, 19), "roman", "NS 1146 Kaulā 31")
	assertSolar(t, SolarFromGregorian(2026, 11, 19), "roman", "NS 1147 Thinlā 1")
	assertSolar(t, SolarFromGregorian(2026, 11, 18), "roman", "NS 1147 Kachhalā 30")

	thinla := SolarFromGregorian(2026, 12, 17)
	assertSolar(t, thinla, "roman", "NS 1147 Thinlā 29")
	if thinla.Year != 1147 || thinla.Month != 2 || thinla.Day != 29 || thinla.Weekday != "thursday" {
		t.Fatalf("thinla: %+v", thinla)
	}
	assertSolar(t, thinla, "devanagari", "ने.सं. ११४७ थिंला २९")
	assertSolar(t, thinla, "ranjana", "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑑒𑑙")
	if _, err := thinla.Text("newar"); err == nil {
		t.Fatal("expected unknown script")
	}
}

func TestSolarLeapDayLandsInChaula(t *testing.T) {
	if !SolarLeap(1144) || SolarLeap(1147) {
		t.Fatal("leap flags")
	}
	leap, _ := SolarMonthLength(1144, 6)
	common, _ := SolarMonthLength(1147, 6)
	if leap != 30 || common != 29 {
		t.Fatalf("chaula lengths %d %d", leap, common)
	}
	assertSolar(t, SolarFromGregorian(2024, 3, 17), "roman", "NS 1144 Chillā 30")
	assertSolar(t, SolarFromGregorian(2024, 3, 18), "roman", "NS 1144 Chaulā 1")
	assertSolar(t, SolarFromGregorian(2024, 4, 16), "roman", "NS 1144 Chaulā 30")
	assertSolar(t, SolarFromGregorian(2027, 3, 18), "roman", "NS 1147 Chillā 30")
	assertSolar(t, SolarFromGregorian(2027, 3, 19), "roman", "NS 1147 Chaulā 1")
	assertSolar(t, SolarFromGregorian(2024, 4, 17), "roman", "NS 1144 Bachhalā 1")
	assertSolar(t, SolarFromGregorian(2027, 4, 17), "roman", "NS 1147 Bachhalā 1")
}

func TestSolarRoundTrip(t *testing.T) {
	for _, year := range []int{1147, 1144, 0} {
		start, err := SolarFromParts(year, 1, 1)
		if err != nil {
			t.Fatal(err)
		}
		finish, err := SolarFromParts(year+1, 1, 1)
		if err != nil {
			t.Fatal(err)
		}
		end := time.Date(finish.GregorianYear, time.Month(finish.GregorianMonth), finish.GregorianDay, 0, 0, 0, 0, time.UTC)
		count := 0
		for cursor := time.Date(start.GregorianYear, time.Month(start.GregorianMonth), start.GregorianDay, 0, 0, 0, 0, time.UTC); cursor.Before(end); cursor = cursor.AddDate(0, 0, 1) {
			solar := SolarFromGregorian(cursor.Year(), int(cursor.Month()), cursor.Day())
			restored, err := SolarFromParts(solar.Year, solar.Month, solar.Day)
			if err != nil {
				t.Fatal(err)
			}
			if solar.Year != year || restored.GregorianYear != cursor.Year() || restored.GregorianMonth != int(cursor.Month()) || restored.GregorianDay != cursor.Day() {
				t.Fatalf("%s -> %+v restored %+v", cursor.Format("2006-01-02"), solar, restored)
			}
			count++
		}
		want := 365
		if SolarLeap(year) {
			want = 366
		}
		if count != want {
			t.Fatalf("year %d has %d days", year, count)
		}
	}
}

func TestSolarRejectedDates(t *testing.T) {
	if _, err := SolarFromParts(1147, 6, 30); err == nil {
		t.Fatal("expected missing chaula day")
	}
	if _, err := SolarFromParts(1147, 1, 0); err == nil {
		t.Fatal("expected day 0 to fail")
	}
	if _, err := SolarFromParts(1147, 13, 1); err == nil || !strings.Contains(err.Error(), "month must be 1..12") {
		t.Fatal(err)
	}
}

func TestSolarEpochAndCenturyLeaps(t *testing.T) {
	assertSolar(t, SolarFromGregorian(879, 10, 20), "roman", "NS 0 Kachhalā 1")
	if !SolarLeap(1120) || SolarLeap(1020) {
		t.Fatal("century leaps")
	}
}

func TestLunarScripts(t *testing.T) {
	date := FromGregorian(2026, 12, 17)
	got, err := date.Text("roman")
	if err != nil || got != "NS 1147 Thinlā Thwa Aṣṭamī" {
		t.Fatalf("%q %v", got, err)
	}
	got, err = date.Text("devanagari")
	if err != nil || got != "ने.सं. ११४७ थिंला थ्व अष्टमी" {
		t.Fatalf("%q %v", got, err)
	}
	got, err = date.Text("ranjana")
	if err != nil || got != "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑐠𑑂𑐰𑑅 𑐀𑐲𑑂𑐚𑐩𑐷" {
		t.Fatalf("%q %v", got, err)
	}
	anala, err := FromGregorian(2026, 5, 17).Text("ranjana")
	if err != nil || !strings.Contains(anala, "𑐀𑐣𑐮𑐵") {
		t.Fatalf("%q %v", anala, err)
	}
	nhanla, err := FromGregorian(1983, 1, 20).Text("ranjana")
	if err != nil || !strings.Contains(nhanla, "𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵-𑐳𑐶𑐮𑐵") {
		t.Fatalf("%q %v", nhanla, err)
	}
	if _, err := date.Text("newar"); err == nil {
		t.Fatal("expected unknown script")
	}
}

func assertSolar(t *testing.T, date SolarDate, script, want string) {
	t.Helper()
	got, err := date.Text(script)
	if err != nil {
		t.Fatal(err)
	}
	if got != want {
		t.Fatalf("got %q, want %q", got, want)
	}
}
