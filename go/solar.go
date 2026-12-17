package nepalsambat

import (
	"fmt"
	"time"
)

var solarMonthLengths = []int{30, 30, 30, 30, 30, 29, 31, 31, 31, 31, 31, 31}

// SolarDate is the fixed Nepal Sambat date. Year N runs from 20 October of
// Gregorian year N+879 through 19 October of N+880.
type SolarDate struct {
	Year           int
	Month          int
	Day            int
	Weekday        string
	GregorianYear  int
	GregorianMonth int
	GregorianDay   int
}

func gregorianLeap(year int) bool {
	return year%4 == 0 && (year%100 != 0 || year%400 == 0)
}

// SolarLeap reports whether Chaulā of this Nepal Sambat year has 30 days.
func SolarLeap(year int) bool { return gregorianLeap(year + 880) }

// SolarMonthLength returns the number of civil days in a solar month.
func SolarMonthLength(year, month int) (int, error) {
	if month < 1 || month > 12 {
		return 0, fmt.Errorf("month must be 1..12")
	}
	length := solarMonthLengths[month-1]
	if month == 6 && SolarLeap(year) {
		length++
	}
	return length, nil
}

// SolarFromGregorian converts a proleptic Gregorian civil day.
func SolarFromGregorian(year, month, day int) SolarDate {
	nsYear := year - 880
	if month > 10 || (month == 10 && day >= 20) {
		nsYear = year - 879
	}
	start := time.Date(nsYear+879, time.October, 20, 0, 0, 0, 0, time.UTC)
	current := time.Date(year, time.Month(month), day, 0, 0, 0, 0, time.UTC)
	offset := int(current.Sub(start) / (24 * time.Hour))
	for index := range solarMonthLengths {
		nsMonth := index + 1
		length, _ := SolarMonthLength(nsYear, nsMonth)
		if offset < length {
			return newSolar(current, nsYear, nsMonth, offset+1)
		}
		offset -= length
	}
	panic(fmt.Sprintf("solar year %d does not contain %04d-%02d-%02d", nsYear, year, month, day))
}

// SolarFromParts builds the Gregorian day for a solar Nepal Sambat date.
func SolarFromParts(year, month, day int) (SolarDate, error) {
	if month < 1 || month > 12 {
		return SolarDate{}, fmt.Errorf("month must be 1..12")
	}
	length, err := SolarMonthLength(year, month)
	if err != nil {
		return SolarDate{}, err
	}
	if day < 1 || day > length {
		return SolarDate{}, fmt.Errorf("no solar Nepal Sambat date %d-%d-%d", year, month, day)
	}
	offset := day - 1
	for index := 1; index < month; index++ {
		extra, _ := SolarMonthLength(year, index)
		offset += extra
	}
	gregorian := time.Date(year+879, time.October, 20, 0, 0, 0, 0, time.UTC).AddDate(0, 0, offset)
	return newSolar(gregorian, year, month, day), nil
}

// Text renders the solar date in roman, devanagari, or ranjana (Unicode Newa).
func (d SolarDate) Text(script string) (string, error) {
	name, err := indexedName(d.Month, script, months, monthsDevanagari, monthsRanjana)
	if err != nil {
		return "", err
	}
	if script == "roman" {
		return fmt.Sprintf("NS %d %s %d", d.Year, name, d.Day), nil
	}
	era := eraDevanagari
	if script == "ranjana" {
		era = eraRanjana
	}
	yearText, err := scriptDigits(d.Year, script)
	if err != nil {
		return "", err
	}
	dayText, err := scriptDigits(d.Day, script)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%s %s %s %s", era, yearText, name, dayText), nil
}

func newSolar(gregorian time.Time, year, month, day int) SolarDate {
	return SolarDate{
		Year: year, Month: month, Day: day, Weekday: weekdays[gregorian.Weekday()],
		GregorianYear: gregorian.Year(), GregorianMonth: int(gregorian.Month()), GregorianDay: gregorian.Day(),
	}
}
