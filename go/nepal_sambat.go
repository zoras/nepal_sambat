// Package nepalsambat converts a proleptic Gregorian civil day to Nepal Sambat.
// The lunar date is the tithi at sunrise over Kaal Bhairab, Kathmandu. The solar
// date is the fixed calendar that begins on 20 October. Both follow the
// nepal_sambat Ruby gem.
package nepalsambat

import "math"

const (
	j2000           = 2451545.0
	synodicMonth    = 29.530588861
	elongationRate  = 12.190749
	siderealYear    = 365.25636
	vrishchika      = 210.0
	kathmanduLat    = 27.7172
	kathmanduLon    = 85.3240
	kathmanduElev   = 1400.0
	kathmanduOffset = 5.75
)

// Meeus Table 47.A: D, M, M', F, coefficient in units of 1e-6 degree.
var lunarTerms = [][5]float64{
	{0, 0, 1, 0, 6288774},
	{2, 0, -1, 0, 1274027},
	{2, 0, 0, 0, 658314},
	{0, 0, 2, 0, 213618},
	{0, 1, 0, 0, -185116},
	{0, 0, 0, 2, -114332},
	{2, 0, -2, 0, 58793},
	{2, -1, -1, 0, 57066},
	{2, 0, 1, 0, 53322},
	{2, -1, 0, 0, 45758},
	{0, 1, -1, 0, -40923},
	{1, 0, 0, 0, -34720},
	{0, 1, 1, 0, -30383},
	{2, 0, 0, -2, 15327},
	{0, 0, 1, 2, -12528},
	{0, 0, 1, -2, 10980},
	{4, 0, -1, 0, 10675},
	{0, 0, 3, 0, 10034},
	{4, 0, -2, 0, 8548},
	{2, 1, -1, 0, -7888},
	{2, 1, 0, 0, -6766},
	{1, 0, -1, 0, -5163},
	{1, 1, 0, 0, 4987},
	{2, -1, 1, 0, 4036},
	{2, 0, 2, 0, 3994},
	{4, 0, 0, 0, 3861},
	{2, 0, -3, 0, 3665},
	{0, 1, -2, 0, -2689},
	{2, 0, -1, 2, -2602},
	{2, -1, -2, 0, 2390},
	{1, 0, 1, 0, -2348},
	{2, -2, 0, 0, 2236},
	{0, 1, 2, 0, -2120},
	{0, 2, 0, 0, -2069},
	{2, -2, -1, 0, 2048},
	{2, 0, 1, -2, -1773},
	{2, 0, 0, 2, -1595},
	{4, -1, -1, 0, 1215},
	{0, 0, 2, 2, -1110},
	{3, 0, -1, 0, -892},
	{2, 1, 1, 0, -810},
	{4, -1, -2, 0, 759},
	{0, 2, -1, 0, -713},
	{2, 2, -1, 0, -700},
	{2, 1, -2, 0, 691},
	{2, -1, 0, -2, 596},
	{4, 0, 1, 0, 549},
	{0, 0, 4, 0, 537},
	{4, -1, 0, 0, 520},
	{1, 0, -2, 0, -487},
	{2, 1, 0, -2, -399},
	{0, 0, 2, -2, -381},
	{1, 1, 1, 0, 351},
	{3, 0, -2, 0, -340},
	{4, 0, -3, 0, 330},
	{2, -1, 2, 0, 327},
	{0, 2, 1, 0, -323},
	{1, 1, -1, 0, 299},
	{2, 0, 3, 0, 294},
}

var months = []string{
	"Kachhalā", "Thinlā", "Pohelā", "Sillā", "Chillā", "Chaulā",
	"Bachhalā", "Tachhalā", "Dillā", "Gunlā", "Yanlā", "Kaulā",
}

var tithis = []string{
	"Pāru", "Dvitīyā", "Tṛtīyā", "Caturthī", "Pañcamī", "Ṣaṣṭhī",
	"Saptamī", "Aṣṭamī", "Navamī", "Daśamī", "Ekādaśī", "Dvādaśī",
	"Trayodaśī", "Caturdaśī",
}

var weekdays = []string{"sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"}

// Date is the Nepal Sambat date in force at Kathmandu sunrise.
type Date struct {
	Year             int
	Month            int
	MonthName        string
	MonthType        int
	Paksha           string
	Tithi            int
	TithiName        string
	TithiType        int
	LunarDay         int
	Weekday          string
	SkippedMonth     int
	SkippedMonthName string
	Anala            bool
	Nhanla           bool
}

// FromGregorian converts a proleptic Gregorian civil day.
func FromGregorian(year, month, day int) Date {
	today := observe(year, month, day)
	py, pm, pd := previousCivil(year, month, day)
	yesterday := observe(py, pm, pd)
	kind := tithiType(today.lunarDay, yesterday.lunarDay)
	name := romanMonth(today.month)
	skipped := ""
	if today.monthType == 3 {
		name = "Analā"
	} else if today.monthType == 4 {
		skipped = romanMonth(today.skipped)
		name = romanMonth(today.month) + "-" + skipped
	}
	return Date{
		Year: today.year, Month: today.month, MonthName: name, MonthType: today.monthType,
		Paksha: today.paksha, Tithi: today.tithi, TithiName: tithiName(today.paksha, today.tithi),
		TithiType: kind, LunarDay: today.lunarDay, Weekday: today.weekday,
		SkippedMonth: today.skipped, SkippedMonthName: skipped, Anala: today.monthType == 3, Nhanla: today.monthType == 4,
	}
}

type observation struct {
	year, month, monthType, tithi, lunarDay, skipped int
	paksha, weekday                                  string
}

func observe(year, month, day int) observation {
	sunriseTT := utToTT(sunriseJDUT(year, month, day))
	lunarDay := lunarDayNumber(elongation(sunriseTT))
	previousMoon, nextMoon := lunationBounds(sunriseTT)
	resolved := resolveMonth(siderealSolarLongitude(previousMoon), siderealSolarLongitude(nextMoon))
	paksha := "ga"
	tithi := lunarDay - 15
	if lunarDay <= 15 {
		paksha = "thwa"
		tithi = lunarDay
	}
	return observation{
		year: nsYear(siderealSolarLongitude(nextMoon), nextMoon), month: resolved.number,
		monthType: resolved.kind, tithi: tithi, lunarDay: lunarDay, skipped: resolved.skipped,
		paksha: paksha, weekday: weekdays[imod(int(math.Floor(julianDay(year, month, float64(day))+1.5)), 7)],
	}
}

func previousCivil(year, month, day int) (int, int, int) {
	y, m, d := civil(julianDay(year, month, float64(day)) - 1)
	return y, m, int(math.Round(d))
}

func romanMonth(index int) string { return months[index-1] }

func tithiName(paksha string, tithi int) string {
	if tithi == 15 {
		if paksha == "thwa" {
			return "Punhi"
		}
		return "Āmai"
	}
	return tithis[tithi-1]
}

func mod(value, period float64) float64 {
	r := math.Mod(value, period)
	if r < 0 {
		r += period
	}
	return r
}

func imod(value, period int) int {
	r := value % period
	if r < 0 {
		r += period
	}
	return r
}

func wrap360(degrees float64) float64 { return mod(degrees, 360) }

func sind(degrees float64) float64 { return math.Sin(wrap360(degrees) * math.Pi / 180) }

func cosd(degrees float64) float64 { return math.Cos(wrap360(degrees) * math.Pi / 180) }

func julianDay(year, month int, day float64) float64 {
	if month <= 2 {
		year--
		month += 12
	}
	a := math.Floor(float64(year) / 100)
	b := 2 - a + math.Floor(a/4)
	return math.Floor(365.25*float64(year+4716)) + math.Floor(30.6001*float64(month+1)) + day + b - 1524.5
}

func civil(jd float64) (int, int, float64) {
	z := math.Floor(jd + 0.5)
	f := jd + 0.5 - z
	a := z
	if z >= 2299161 {
		alpha := math.Floor((z - 1867216.25) / 36524.25)
		a = z + 1 + alpha - math.Floor(alpha/4)
	}
	b := a + 1524
	c := math.Floor((b - 122.1) / 365.25)
	d := math.Floor(365.25 * c)
	e := math.Floor((b - d) / 30.6001)
	day := b - d - math.Floor(30.6001*e) + f
	month := e - 13
	if e < 14 {
		month = e - 1
	}
	year := c - 4715
	if month > 2 {
		year = c - 4716
	}
	return int(year), int(month), day
}

func deltaT(decimalYear float64) float64 {
	y := decimalYear
	switch {
	case y < -500:
		u := (y - 1820) / 100
		return -20 + 32*u*u
	case y < 500:
		u := y / 100
		return 10583.6 - 1014.41*u + 33.78311*math.Pow(u, 2) - 5.952053*math.Pow(u, 3) -
			0.1798452*math.Pow(u, 4) + 0.022174192*math.Pow(u, 5) + 0.0090316521*math.Pow(u, 6)
	case y < 1600:
		u := (y - 1000) / 100
		return 1574.2 - 556.01*u + 71.23472*math.Pow(u, 2) + 0.319781*math.Pow(u, 3) -
			0.8503463*math.Pow(u, 4) - 0.005050998*math.Pow(u, 5) + 0.0083572073*math.Pow(u, 6)
	case y < 1700:
		t := y - 1600
		return 120 - 0.9808*t - 0.01532*t*t + math.Pow(t, 3)/7129
	case y < 1800:
		t := y - 1700
		return 8.83 + 0.1603*t - 0.0059285*t*t + 0.00013336*math.Pow(t, 3) - math.Pow(t, 4)/1174000
	case y < 1860:
		t := y - 1800
		return 13.72 - 0.332447*t + 0.0068612*t*t + 0.0041116*math.Pow(t, 3) -
			0.00037436*math.Pow(t, 4) + 0.0000121272*math.Pow(t, 5) - 0.0000001699*math.Pow(t, 6) + 0.000000000875*math.Pow(t, 7)
	case y < 1900:
		t := y - 1860
		return 7.62 + 0.5737*t - 0.251754*t*t + 0.01680668*math.Pow(t, 3) -
			0.0004473624*math.Pow(t, 4) + math.Pow(t, 5)/233174
	case y < 1920:
		t := y - 1900
		return -2.79 + 1.494119*t - 0.0598939*t*t + 0.0061966*math.Pow(t, 3) - 0.000197*math.Pow(t, 4)
	case y < 1941:
		t := y - 1920
		return 21.20 + 0.84493*t - 0.076100*t*t + 0.0020936*math.Pow(t, 3)
	case y < 1961:
		t := y - 1950
		return 29.07 + 0.407*t - t*t/233 + math.Pow(t, 3)/2547
	case y < 1986:
		t := y - 1975
		return 45.45 + 1.067*t - t*t/260 - math.Pow(t, 3)/718
	case y < 2005:
		t := y - 2000
		return 63.86 + 0.3345*t - 0.060374*t*t + 0.0017275*math.Pow(t, 3) + 0.000651814*math.Pow(t, 4) + 0.00002373599*math.Pow(t, 5)
	case y < 2050:
		t := y - 2000
		return 62.92 + 0.32217*t + 0.005589*t*t
	case y < 2150:
		u := (y - 1820) / 100
		return -20 + 32*u*u - 0.5628*(2150-y)
	default:
		u := (y - 1820) / 100
		return -20 + 32*u*u
	}
}

func decimalYear(jd float64) float64 {
	year, month, day := civil(jd)
	return float64(year) + (float64(month)-0.5)/12 + (day-1)/365.25
}

func utToTT(jdUT float64) float64 { return jdUT + deltaT(decimalYear(jdUT))/86400 }

func ttToUT(jdTT float64) float64 { return jdTT - deltaT(decimalYear(jdTT))/86400 }

func solarLongitude(jdTT float64) float64 {
	t := (jdTT - j2000) / 36525
	l0 := wrap360(280.46646 + 36000.76983*t + 0.0003032*t*t)
	m := wrap360(357.52911 + 35999.05029*t - 0.0001537*t*t)
	c := (1.914602-0.004817*t-0.000014*t*t)*sind(m) +
		(0.019993-0.000101*t)*sind(2*m) +
		0.000289*sind(3*m)
	omega := 125.04 - 1934.136*t
	return wrap360(l0 + c - 0.00569 - 0.00478*sind(omega))
}

func lunarLongitude(jdTT float64) float64 {
	t := (jdTT - j2000) / 36525
	t2, t3, t4 := t*t, t*t*t, t*t*t*t
	lp := wrap360(218.3164477 + 481267.88123421*t - 0.0015786*t2 + t3/538841 - t4/65194000)
	d := wrap360(297.8501921 + 445267.1114034*t - 0.0018819*t2 + t3/545868 - t4/113065000)
	m := wrap360(357.5291092 + 35999.0502909*t - 0.0001536*t2 + t3/24490000)
	mp := wrap360(134.9633964 + 477198.8675055*t + 0.0087414*t2 + t3/69699 - t4/14712000)
	f := wrap360(93.2720950 + 483202.0175233*t - 0.0036539*t2 - t3/3526000 + t4/863310000)
	e := 1 - 0.002516*t - 0.0000074*t2
	e2 := e * e
	sigma := 0.0
	for _, term := range lunarTerms {
		cm := term[1]
		factor := 1.0
		if math.Abs(cm) == 1 {
			factor = e
		} else if math.Abs(cm) == 2 {
			factor = e2
		}
		sigma += term[4] * factor * sind(term[0]*d+cm*m+term[2]*mp+term[3]*f)
	}
	sigma += 3958 * sind(119.75+131.849*t)
	sigma += 1962 * sind(lp-f)
	sigma += 318 * sind(53.09+479264.290*t)
	return wrap360(lp + sigma/1000000)
}

func apparentLunarLongitude(jdTT float64) float64 {
	t := (jdTT - j2000) / 36525
	return wrap360(lunarLongitude(jdTT) + -0.00478*sind(125.04452-1934.136261*t))
}

func siderealSolarLongitude(jdTT float64) float64 {
	t := (jdTT - j2000) / 36525
	ayanamsa := 23.85709233 + (5028.796195*t+1.1054348*t*t)/3600
	return wrap360(solarLongitude(jdTT) - ayanamsa)
}

func signedElongation(jdTT float64) float64 {
	angle := wrap360(apparentLunarLongitude(jdTT) - solarLongitude(jdTT))
	if angle > 180 {
		return angle - 360
	}
	return angle
}

func elongation(jdTT float64) float64 {
	return wrap360(apparentLunarLongitude(jdTT) - solarLongitude(jdTT))
}

func sunriseJDUT(year, month, day int) float64 {
	jdNoon := julianDay(year, month, float64(day)+(12-kathmanduOffset)/24)
	dt := deltaT(float64(year) + (float64(month)-0.5)/12)
	n := math.Round(jdNoon - j2000 - 0.0009 + dt/86400)
	jStar := n + 0.0009 - kathmanduLon/360
	meanAnomaly := wrap360(357.5291 + 0.98560028*jStar)
	equation := 1.9148*sind(meanAnomaly) + 0.0200*sind(2*meanAnomaly) + 0.0003*sind(3*meanAnomaly)
	lam := wrap360(meanAnomaly + equation + 180 + 102.9372)
	jTransit := j2000 + jStar + 0.0053*sind(meanAnomaly) - 0.0069*sind(2*lam)
	sinDec := sind(lam) * sind(23.4397)
	cosDec := math.Cos(math.Asin(sinDec))
	altitude := -(0.833 + 0.0353*math.Sqrt(kathmanduElev))
	cosHour := (sind(altitude) - sind(kathmanduLat)*sinDec) / (cosd(kathmanduLat) * cosDec)
	cosHour = math.Min(1, math.Max(-1, cosHour))
	return jTransit - math.Acos(cosHour)/(math.Pi/180)/360
}

func refineNewMoon(jdTT float64) float64 {
	previous := jdTT
	previousElongation := signedElongation(previous)
	current := previous - previousElongation/elongationRate
	for i := 0; i < 20; i++ {
		currentElongation := signedElongation(current)
		if math.Abs(currentElongation) < 1e-8 {
			return current
		}
		slope := (currentElongation - previousElongation) / (current - previous)
		if math.Abs(slope) < 1e-12 {
			break
		}
		next := current - currentElongation/slope
		previous, previousElongation, current = current, currentElongation, next
	}
	return current
}

func lunationBounds(jdTT float64) (float64, float64) {
	phase := elongation(jdTT)
	previous := refineNewMoon(jdTT - (phase/360)*synodicMonth)
	for previous > jdTT+1e-8 {
		previous = refineNewMoon(previous - synodicMonth)
	}
	next := refineNewMoon(previous + synodicMonth)
	for next <= jdTT+1e-8 {
		next = refineNewMoon(next + synodicMonth)
	}
	return previous, next
}

func lunarDayNumber(phase float64) int {
	n := math.Floor(phase / 12)
	if n > 29 {
		n = 29
	}
	if n < 0 {
		n = 0
	}
	return int(n) + 1
}

func tithiType(today, yesterday int) int {
	step := imod(today-yesterday, 30)
	if step == 0 {
		return 8
	}
	if step == 2 {
		return 9
	}
	return 0
}

type monthResolution struct{ number, kind, skipped int }

func resolveMonth(siderealStart, siderealEnd float64) monthResolution {
	rashiStart := imod(int(math.Floor(siderealStart/30)), 12)
	rashiEnd := imod(int(math.Floor(siderealEnd/30)), 12)
	sankrantis := imod(rashiEnd-rashiStart, 12)
	if sankrantis == 0 {
		return monthResolution{number: monthNumber(imod(rashiStart+1, 12)), kind: 3}
	}
	if sankrantis == 2 {
		return monthResolution{number: monthNumber(imod(rashiStart+1, 12)), kind: 4, skipped: monthNumber(rashiEnd)}
	}
	return monthResolution{number: monthNumber(rashiEnd)}
}

func monthNumber(rashi int) int { return imod(rashi-7, 12) + 1 }

func nsYear(siderealEnd, endingNewMoonTT float64) int {
	traveled := mod(siderealEnd-vrishchika, 360)
	sankrantiTT := endingNewMoonTT - (traveled/360)*siderealYear
	year, _, _ := civil(ttToUT(sankrantiTT))
	return year - 879
}
