package nepalsambat

import (
	"fmt"
	"strings"
)

var monthsDevanagari = []string{
	"कछला", "थिंला", "पोहेला", "सिल्ला", "चिल्ला", "चौला",
	"बछला", "तछला", "दिल्ला", "गुंला", "ञला", "कौला",
}

var monthsRanjana = []string{
	"𑐎𑐕𑐮𑐵", "𑐠𑐶𑑄𑐮𑐵", "𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵", "𑐳𑐶𑐮𑐵", "𑐔𑐶𑐮𑐵", "𑐔𑑁𑐮𑐵",
	"𑐧𑐕𑐮𑐵", "𑐟𑐕𑐮𑐵", "𑐡𑐶𑐮𑐵", "𑐐𑐸𑑄𑐮𑐵", "𑐫𑑄𑐮𑐵", "𑐎𑑁𑐮𑐵",
}

var tithisDevanagari = []string{
	"पारु", "द्वितीया", "तृतीया", "चतुर्थी", "पञ्चमी", "षष्ठी", "सप्तमी",
	"अष्टमी", "नवमी", "दशमी", "एकादशी", "द्वादशी", "त्रयोदशी", "चतुर्दशी",
}

var tithisRanjana = []string{
	"𑐥𑐵𑐬𑐸", "𑐡𑑂𑐰𑐶𑐟𑐷𑐫𑐵", "𑐟𑐺𑐟𑐷𑐫𑐵", "𑐔𑐟𑐸𑐬𑑂𑐠𑐷", "𑐥𑐘𑑂𑐔𑐩𑐷", "𑐲𑐲𑑂𑐛𑐷", "𑐳𑐥𑑂𑐟𑐩𑐷",
	"𑐀𑐲𑑂𑐚𑐩𑐷", "𑐣𑐰𑐩𑐷", "𑐡𑐱𑐩𑐷", "𑐊𑐎𑐵𑐡𑐱𑐷", "𑐡𑑂𑐰𑐵𑐡𑐱𑐷", "𑐟𑑂𑐬𑐫𑑀𑐡𑐱𑐷", "𑐔𑐟𑐸𑐬𑑂𑐡𑐱𑐷",
}

const (
	analaDevanagari  = "अनला"
	analaRanjana     = "𑐀𑐣𑐮𑐵"
	punhiDevanagari  = "पुन्हि"
	punhiRanjana     = "𑐥𑐸𑐣𑑂𑐴𑐶"
	amaiDevanagari   = "आमै"
	amaiRanjana      = "𑐁𑐩𑐿"
	thwaDevanagari   = "थ्व"
	thwaRanjana      = "𑐠𑑂𑐰𑑅"
	gaDevanagari     = "गा"
	gaRanjana        = "𑐐𑐵𑑅"
	eraDevanagari    = "ने.सं."
	eraRanjana       = "𑐣𑐾.𑐳𑑄"
	digitsDevanagari = "०१२३४५६७८९"
	digitsRanjana    = "𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙"
)

func pick(script, roman, devanagari, ranjana string) (string, error) {
	switch script {
	case "roman":
		return roman, nil
	case "devanagari":
		return devanagari, nil
	case "ranjana":
		return ranjana, nil
	default:
		return "", fmt.Errorf("unknown script %q", script)
	}
}

func indexedName(index int, script string, roman, devanagari, ranjana []string) (string, error) {
	names, err := nameList(script, roman, devanagari, ranjana)
	if err != nil {
		return "", err
	}
	if index < 1 || index > len(names) {
		return "", fmt.Errorf("name %d is outside 1..%d", index, len(names))
	}
	return names[index-1], nil
}

func nameList(script string, roman, devanagari, ranjana []string) ([]string, error) {
	switch script {
	case "roman":
		return roman, nil
	case "devanagari":
		return devanagari, nil
	case "ranjana":
		return ranjana, nil
	default:
		return nil, fmt.Errorf("unknown script %q", script)
	}
}

func monthLabel(month, monthType, skipped int, script string) (string, error) {
	if monthType == 3 {
		return pick(script, "Analā", analaDevanagari, analaRanjana)
	}
	name, err := indexedName(month, script, months, monthsDevanagari, monthsRanjana)
	if err != nil {
		return "", err
	}
	if monthType == 4 {
		other, err := indexedName(skipped, script, months, monthsDevanagari, monthsRanjana)
		if err != nil {
			return "", err
		}
		return name + "-" + other, nil
	}
	return name, nil
}

func scriptDigits(value int, script string) (string, error) {
	alphabet := digitsDevanagari
	if script == "ranjana" {
		alphabet = digitsRanjana
	} else if script != "devanagari" {
		return "", fmt.Errorf("unknown script %q", script)
	}
	digits := []rune(alphabet)
	var out strings.Builder
	for _, char := range fmt.Sprintf("%d", value) {
		if char >= '0' && char <= '9' {
			out.WriteRune(digits[char-'0'])
		} else {
			out.WriteRune(char)
		}
	}
	return out.String(), nil
}

// Text renders the lunar date in roman, devanagari, or ranjana (Unicode Newa).
func (d Date) Text(script string) (string, error) {
	month, err := monthLabel(d.Month, d.MonthType, d.SkippedMonth, script)
	if err != nil {
		return "", err
	}
	pakshaRoman, pakshaDevanagari, pakshaRanjana := "Gā", gaDevanagari, gaRanjana
	if d.Paksha == "thwa" {
		pakshaRoman, pakshaDevanagari, pakshaRanjana = "Thwa", thwaDevanagari, thwaRanjana
	}
	paksha, err := pick(script, pakshaRoman, pakshaDevanagari, pakshaRanjana)
	if err != nil {
		return "", err
	}
	var tithi string
	if d.Tithi == 15 {
		fullRoman, fullDevanagari, fullRanjana := "Āmai", amaiDevanagari, amaiRanjana
		if d.Paksha == "thwa" {
			fullRoman, fullDevanagari, fullRanjana = "Punhi", punhiDevanagari, punhiRanjana
		}
		tithi, err = pick(script, fullRoman, fullDevanagari, fullRanjana)
	} else {
		tithi, err = indexedName(d.Tithi, script, tithis, tithisDevanagari, tithisRanjana)
	}
	if err != nil {
		return "", err
	}
	if script == "roman" {
		return fmt.Sprintf("NS %d %s %s %s", d.Year, month, paksha, tithi), nil
	}
	era := eraDevanagari
	if script == "ranjana" {
		era = eraRanjana
	}
	year, err := scriptDigits(d.Year, script)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%s %s %s %s %s", era, year, month, paksha, tithi), nil
}
