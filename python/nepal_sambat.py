"""Lunar and solar Nepal Sambat.

The lunar date is the tithi at Kathmandu sunrise. The solar date counts civil
days from 20 October. Names are Roman, Devanagari, and Unicode Newa. This is a
port of the nepal_sambat Ruby gem.
"""

import math
from dataclasses import dataclass
from datetime import date, timedelta

J2000 = 2451545.0
SYNODIC_MONTH = 29.530588861
ELONGATION_RATE = 12.190749
SIDEREAL_YEAR = 365.25636
VRISHCHIKA = 210.0
LATITUDE = 27.7172
LONGITUDE = 85.3240
ELEVATION = 1400.0
UTC_OFFSET = 5.75

# Meeus Table 47.A: D, M, M', F, coefficient in units of 1e-6 degree.
LUNAR_TERMS = (
    (0, 0, 1, 0, 6288774),
    (2, 0, -1, 0, 1274027),
    (2, 0, 0, 0, 658314),
    (0, 0, 2, 0, 213618),
    (0, 1, 0, 0, -185116),
    (0, 0, 0, 2, -114332),
    (2, 0, -2, 0, 58793),
    (2, -1, -1, 0, 57066),
    (2, 0, 1, 0, 53322),
    (2, -1, 0, 0, 45758),
    (0, 1, -1, 0, -40923),
    (1, 0, 0, 0, -34720),
    (0, 1, 1, 0, -30383),
    (2, 0, 0, -2, 15327),
    (0, 0, 1, 2, -12528),
    (0, 0, 1, -2, 10980),
    (4, 0, -1, 0, 10675),
    (0, 0, 3, 0, 10034),
    (4, 0, -2, 0, 8548),
    (2, 1, -1, 0, -7888),
    (2, 1, 0, 0, -6766),
    (1, 0, -1, 0, -5163),
    (1, 1, 0, 0, 4987),
    (2, -1, 1, 0, 4036),
    (2, 0, 2, 0, 3994),
    (4, 0, 0, 0, 3861),
    (2, 0, -3, 0, 3665),
    (0, 1, -2, 0, -2689),
    (2, 0, -1, 2, -2602),
    (2, -1, -2, 0, 2390),
    (1, 0, 1, 0, -2348),
    (2, -2, 0, 0, 2236),
    (0, 1, 2, 0, -2120),
    (0, 2, 0, 0, -2069),
    (2, -2, -1, 0, 2048),
    (2, 0, 1, -2, -1773),
    (2, 0, 0, 2, -1595),
    (4, -1, -1, 0, 1215),
    (0, 0, 2, 2, -1110),
    (3, 0, -1, 0, -892),
    (2, 1, 1, 0, -810),
    (4, -1, -2, 0, 759),
    (0, 2, -1, 0, -713),
    (2, 2, -1, 0, -700),
    (2, 1, -2, 0, 691),
    (2, -1, 0, -2, 596),
    (4, 0, 1, 0, 549),
    (0, 0, 4, 0, 537),
    (4, -1, 0, 0, 520),
    (1, 0, -2, 0, -487),
    (2, 1, 0, -2, -399),
    (0, 0, 2, -2, -381),
    (1, 1, 1, 0, 351),
    (3, 0, -2, 0, -340),
    (4, 0, -3, 0, 330),
    (2, -1, 2, 0, 327),
    (0, 2, 1, 0, -323),
    (1, 1, -1, 0, 299),
    (2, 0, 3, 0, 294),
)

MONTHS = (
    "Kachhalā", "Thinlā", "Pohelā", "Sillā", "Chillā", "Chaulā",
    "Bachhalā", "Tachhalā", "Dillā", "Gunlā", "Yanlā", "Kaulā",
)
TITHIS = (
    "Pāru", "Dvitīyā", "Tṛtīyā", "Caturthī", "Pañcamī", "Ṣaṣṭhī",
    "Saptamī", "Aṣṭamī", "Navamī", "Daśamī", "Ekādaśī", "Dvādaśī",
    "Trayodaśī", "Caturdaśī",
)
WEEKDAYS = ("sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday")


@dataclass(frozen=True)
class Date:
    year: int
    month: int
    month_name: str
    month_type: int
    paksha: str
    tithi: int
    tithi_name: str
    tithi_type: int
    lunar_day: int
    weekday: str
    skipped_month: int | None
    skipped_month_name: str | None
    anala: bool
    nhanla: bool


def from_gregorian(year, month, day):
    today = _observe(year, month, day)
    yesterday = _observe(*_previous_civil(year, month, day))
    kind = _tithi_type(today["lunar_day"], yesterday["lunar_day"])
    if today["month_type"] == 3:
        month_name = "Analā"
        skipped = None
    elif today["month_type"] == 4:
        skipped = MONTHS[today["skipped"] - 1]
        month_name = f"{MONTHS[today['month'] - 1]}-{skipped}"
    else:
        month_name = MONTHS[today["month"] - 1]
        skipped = None
    paksha = today["paksha"]
    tithi = today["tithi"]
    tithi_name = "Punhi" if tithi == 15 and paksha == "thwa" else "Āmai" if tithi == 15 else TITHIS[tithi - 1]
    return Date(
        year=today["year"],
        month=today["month"],
        month_name=month_name,
        month_type=today["month_type"],
        paksha=paksha,
        tithi=tithi,
        tithi_name=tithi_name,
        tithi_type=kind,
        lunar_day=today["lunar_day"],
        weekday=today["weekday"],
        skipped_month=today["skipped"],
        skipped_month_name=skipped,
        anala=today["month_type"] == 3,
        nhanla=today["month_type"] == 4,
    )


def _observe(year, month, day):
    sunrise_tt = _ut_to_tt(_sunrise_jd_ut(year, month, day))
    lunar_day = _lunar_day_number(_elongation(sunrise_tt))
    previous_moon, next_moon = _lunation_bounds(sunrise_tt)
    resolved = _resolve_month(_sidereal_solar_longitude(previous_moon), _sidereal_solar_longitude(next_moon))
    paksha = "thwa" if lunar_day <= 15 else "ga"
    return {
        "year": _ns_year(_sidereal_solar_longitude(next_moon), next_moon),
        "month": resolved["number"],
        "month_type": resolved["type"],
        "paksha": paksha,
        "tithi": lunar_day if paksha == "thwa" else lunar_day - 15,
        "lunar_day": lunar_day,
        "weekday": WEEKDAYS[math.floor(_julian_day(year, month, day) + 1.5) % 7],
        "skipped": resolved["skipped"],
    }


def _previous_civil(year, month, day):
    y, m, d = _civil(_julian_day(year, month, day) - 1)
    return y, m, round(d)


def _wrap360(degrees):
    return degrees % 360.0


def _sind(degrees):
    return math.sin(_wrap360(degrees) * math.pi / 180.0)


def _cosd(degrees):
    return math.cos(_wrap360(degrees) * math.pi / 180.0)


def _julian_day(year, month, day):
    if month <= 2:
        year -= 1
        month += 12
    a = math.floor(year / 100.0)
    b = 2 - a + math.floor(a / 4.0)
    return math.floor(365.25 * (year + 4716)) + math.floor(30.6001 * (month + 1)) + day + b - 1524.5


def _civil(jd):
    z = math.floor(jd + 0.5)
    f = jd + 0.5 - z
    if z < 2299161:
        a = z
    else:
        alpha = math.floor((z - 1867216.25) / 36524.25)
        a = z + 1 + alpha - math.floor(alpha / 4.0)
    b = a + 1524
    c = math.floor((b - 122.1) / 365.25)
    d = math.floor(365.25 * c)
    e = math.floor((b - d) / 30.6001)
    day = b - d - math.floor(30.6001 * e) + f
    month = e - 1 if e < 14 else e - 13
    year = c - 4716 if month > 2 else c - 4715
    return year, month, day


def _delta_t(decimal_year):
    y = decimal_year
    if y < -500:
        u = (y - 1820) / 100.0
        return -20 + 32 * u * u
    if y < 500:
        u = y / 100.0
        return (10583.6 - 1014.41 * u + 33.78311 * u**2 - 5.952053 * u**3
                - 0.1798452 * u**4 + 0.022174192 * u**5 + 0.0090316521 * u**6)
    if y < 1600:
        u = (y - 1000) / 100.0
        return (1574.2 - 556.01 * u + 71.23472 * u**2 + 0.319781 * u**3
                - 0.8503463 * u**4 - 0.005050998 * u**5 + 0.0083572073 * u**6)
    if y < 1700:
        t = y - 1600
        return 120 - 0.9808 * t - 0.01532 * t**2 + t**3 / 7129.0
    if y < 1800:
        t = y - 1700
        return 8.83 + 0.1603 * t - 0.0059285 * t**2 + 0.00013336 * t**3 - t**4 / 1_174_000.0
    if y < 1860:
        t = y - 1800
        return (13.72 - 0.332447 * t + 0.0068612 * t**2 + 0.0041116 * t**3
                - 0.00037436 * t**4 + 0.0000121272 * t**5 - 0.0000001699 * t**6 + 0.000000000875 * t**7)
    if y < 1900:
        t = y - 1860
        return 7.62 + 0.5737 * t - 0.251754 * t**2 + 0.01680668 * t**3 - 0.0004473624 * t**4 + t**5 / 233_174.0
    if y < 1920:
        t = y - 1900
        return -2.79 + 1.494119 * t - 0.0598939 * t**2 + 0.0061966 * t**3 - 0.000197 * t**4
    if y < 1941:
        t = y - 1920
        return 21.20 + 0.84493 * t - 0.076100 * t**2 + 0.0020936 * t**3
    if y < 1961:
        t = y - 1950
        return 29.07 + 0.407 * t - t**2 / 233.0 + t**3 / 2547.0
    if y < 1986:
        t = y - 1975
        return 45.45 + 1.067 * t - t**2 / 260.0 - t**3 / 718.0
    if y < 2005:
        t = y - 2000
        return (63.86 + 0.3345 * t - 0.060374 * t**2 + 0.0017275 * t**3
                + 0.000651814 * t**4 + 0.00002373599 * t**5)
    if y < 2050:
        t = y - 2000
        return 62.92 + 0.32217 * t + 0.005589 * t**2
    if y < 2150:
        u = (y - 1820) / 100.0
        return -20 + 32 * u * u - 0.5628 * (2150 - y)
    u = (y - 1820) / 100.0
    return -20 + 32 * u * u


def _decimal_year(jd):
    year, month, day = _civil(jd)
    return year + (month - 0.5) / 12.0 + (day - 1) / 365.25


def _ut_to_tt(jd_ut):
    return jd_ut + _delta_t(_decimal_year(jd_ut)) / 86400.0


def _tt_to_ut(jd_tt):
    return jd_tt - _delta_t(_decimal_year(jd_tt)) / 86400.0


def _solar_longitude(jd_tt):
    t = (jd_tt - J2000) / 36525.0
    l0 = _wrap360(280.46646 + 36000.76983 * t + 0.0003032 * t * t)
    m = _wrap360(357.52911 + 35999.05029 * t - 0.0001537 * t * t)
    c = ((1.914602 - 0.004817 * t - 0.000014 * t * t) * _sind(m)
         + (0.019993 - 0.000101 * t) * _sind(2 * m)
         + 0.000289 * _sind(3 * m))
    omega = 125.04 - 1934.136 * t
    return _wrap360(l0 + c - 0.00569 - 0.00478 * _sind(omega))


def _lunar_longitude(jd_tt):
    t = (jd_tt - J2000) / 36525.0
    t2, t3, t4 = t * t, t * t * t, t * t * t * t
    lp = _wrap360(218.3164477 + 481267.88123421 * t - 0.0015786 * t2 + t3 / 538841.0 - t4 / 65194000.0)
    d = _wrap360(297.8501921 + 445267.1114034 * t - 0.0018819 * t2 + t3 / 545868.0 - t4 / 113065000.0)
    m = _wrap360(357.5291092 + 35999.0502909 * t - 0.0001536 * t2 + t3 / 24490000.0)
    mp = _wrap360(134.9633964 + 477198.8675055 * t + 0.0087414 * t2 + t3 / 69699.0 - t4 / 14712000.0)
    f = _wrap360(93.2720950 + 483202.0175233 * t - 0.0036539 * t2 - t3 / 3526000.0 + t4 / 863310000.0)
    e = 1.0 - 0.002516 * t - 0.0000074 * t2
    e2 = e * e
    sigma = 0.0
    for cd, cm, cmp, cf, coef in LUNAR_TERMS:
        factor = e if abs(cm) == 1 else e2 if abs(cm) == 2 else 1.0
        sigma += coef * factor * _sind(cd * d + cm * m + cmp * mp + cf * f)
    sigma += 3958.0 * _sind(119.75 + 131.849 * t)
    sigma += 1962.0 * _sind(lp - f)
    sigma += 318.0 * _sind(53.09 + 479264.290 * t)
    return _wrap360(lp + sigma / 1000000.0)


def _apparent_lunar_longitude(jd_tt):
    t = (jd_tt - J2000) / 36525.0
    return _wrap360(_lunar_longitude(jd_tt) - 0.00478 * _sind(125.04452 - 1934.136261 * t))


def _sidereal_solar_longitude(jd_tt):
    t = (jd_tt - J2000) / 36525.0
    ayanamsa = 23.85709233 + (5028.796195 * t + 1.1054348 * t * t) / 3600.0
    return _wrap360(_solar_longitude(jd_tt) - ayanamsa)


def _signed_elongation(jd_tt):
    angle = _wrap360(_apparent_lunar_longitude(jd_tt) - _solar_longitude(jd_tt))
    return angle - 360.0 if angle > 180.0 else angle


def _elongation(jd_tt):
    return _wrap360(_apparent_lunar_longitude(jd_tt) - _solar_longitude(jd_tt))


def _sunrise_jd_ut(year, month, day):
    jd_noon = _julian_day(year, month, day + (12.0 - UTC_OFFSET) / 24.0)
    dt = _delta_t(year + (month - 0.5) / 12.0)
    n = math.floor(jd_noon - J2000 - 0.0009 + dt / 86400.0 + 0.5)
    j_star = n + 0.0009 - LONGITUDE / 360.0
    mean_anomaly = _wrap360(357.5291 + 0.98560028 * j_star)
    equation = 1.9148 * _sind(mean_anomaly) + 0.0200 * _sind(2 * mean_anomaly) + 0.0003 * _sind(3 * mean_anomaly)
    lam = _wrap360(mean_anomaly + equation + 180.0 + 102.9372)
    j_transit = J2000 + j_star + 0.0053 * _sind(mean_anomaly) - 0.0069 * _sind(2 * lam)
    sin_dec = _sind(lam) * _sind(23.4397)
    cos_dec = math.cos(math.asin(sin_dec))
    altitude = -(0.833 + 0.0353 * math.sqrt(ELEVATION))
    cos_hour = (_sind(altitude) - _sind(LATITUDE) * sin_dec) / (_cosd(LATITUDE) * cos_dec)
    cos_hour = min(1.0, max(-1.0, cos_hour))
    hour_angle = math.acos(cos_hour) / (math.pi / 180.0)
    return j_transit - hour_angle / 360.0


def _refine_new_moon(jd_tt):
    previous = jd_tt
    previous_elongation = _signed_elongation(previous)
    current = previous - previous_elongation / ELONGATION_RATE
    for _ in range(20):
        current_elongation = _signed_elongation(current)
        if abs(current_elongation) < 1e-8:
            return current
        slope = (current_elongation - previous_elongation) / (current - previous)
        if abs(slope) < 1e-12:
            break
        nxt = current - current_elongation / slope
        previous, previous_elongation, current = current, current_elongation, nxt
    return current


def _lunation_bounds(jd_tt):
    phase = _elongation(jd_tt)
    previous = _refine_new_moon(jd_tt - (phase / 360.0) * SYNODIC_MONTH)
    while previous > jd_tt + 1e-8:
        previous = _refine_new_moon(previous - SYNODIC_MONTH)
    nxt = _refine_new_moon(previous + SYNODIC_MONTH)
    while nxt <= jd_tt + 1e-8:
        nxt = _refine_new_moon(nxt + SYNODIC_MONTH)
    return previous, nxt


def _lunar_day_number(phase):
    return min(max(math.floor(phase / 12.0), 0), 29) + 1


def _tithi_type(today, yesterday):
    step = (today - yesterday) % 30
    if step == 0:
        return 8
    if step == 2:
        return 9
    return 0


def _month_number(rashi):
    return (rashi - 7) % 12 + 1


def _resolve_month(sidereal_start, sidereal_end):
    rashi_start = math.floor(sidereal_start / 30.0) % 12
    rashi_end = math.floor(sidereal_end / 30.0) % 12
    sankrantis = (rashi_end - rashi_start) % 12
    if sankrantis == 0:
        return {"number": _month_number((rashi_start + 1) % 12), "type": 3, "skipped": None}
    if sankrantis == 2:
        return {"number": _month_number((rashi_start + 1) % 12), "type": 4, "skipped": _month_number(rashi_end)}
    return {"number": _month_number(rashi_end), "type": 0, "skipped": None}


def _ns_year(sidereal_end, ending_new_moon_tt):
    traveled = (sidereal_end - VRISHCHIKA) % 360.0
    sankranti_tt = ending_new_moon_tt - (traveled / 360.0) * SIDEREAL_YEAR
    year, _, _ = _civil(_tt_to_ut(sankranti_tt))
    return year - 879


MONTHS_DEVANAGARI = (
    "कछला", "थिंला", "पोहेला", "सिल्ला", "चिल्ला", "चौला",
    "बछला", "तछला", "दिल्ला", "गुंला", "ञला", "कौला",
)
MONTHS_RANJANA = (
    "𑐎𑐕𑐮𑐵", "𑐠𑐶𑑄𑐮𑐵", "𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵", "𑐳𑐶𑐮𑐵", "𑐔𑐶𑐮𑐵", "𑐔𑑁𑐮𑐵",
    "𑐧𑐕𑐮𑐵", "𑐟𑐕𑐮𑐵", "𑐡𑐶𑐮𑐵", "𑐐𑐸𑑄𑐮𑐵", "𑐫𑑄𑐮𑐵", "𑐎𑑁𑐮𑐵",
)
TITHIS_DEVANAGARI = (
    "पारु", "द्वितीया", "तृतीया", "चतुर्थी", "पञ्चमी", "षष्ठी", "सप्तमी",
    "अष्टमी", "नवमी", "दशमी", "एकादशी", "द्वादशी", "त्रयोदशी", "चतुर्दशी",
)
TITHIS_RANJANA = (
    "𑐥𑐵𑐬𑐸", "𑐡𑑂𑐰𑐶𑐟𑐷𑐫𑐵", "𑐟𑐺𑐟𑐷𑐫𑐵", "𑐔𑐟𑐸𑐬𑑂𑐠𑐷", "𑐥𑐘𑑂𑐔𑐩𑐷", "𑐲𑐲𑑂𑐛𑐷", "𑐳𑐥𑑂𑐟𑐩𑐷",
    "𑐀𑐲𑑂𑐚𑐩𑐷", "𑐣𑐰𑐩𑐷", "𑐡𑐱𑐩𑐷", "𑐊𑐎𑐵𑐡𑐱𑐷", "𑐡𑑂𑐰𑐵𑐡𑐱𑐷", "𑐟𑑂𑐬𑐫𑑀𑐡𑐱𑐷", "𑐔𑐟𑐸𑐬𑑂𑐡𑐱𑐷",
)
_SCRIPTS = {
    "anala": ("Analā", "अनला", "𑐀𑐣𑐮𑐵"),
    "punhi": ("Punhi", "पुन्हि", "𑐥𑐸𑐣𑑂𑐴𑐶"),
    "amai": ("Āmai", "आमै", "𑐁𑐩𑐿"),
    "thwa": ("Thwa", "थ्व", "𑐠𑑂𑐰𑑅"),
    "ga": ("Gā", "गा", "𑐐𑐵𑑅"),
}
_ERAS = {"devanagari": "ने.सं.", "ranjana": "𑐣𑐾.𑐳𑑄"}
_DIGITS = {"devanagari": "०१२३४५६७८९", "ranjana": "𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙"}
_SOLAR_LENGTHS = (30, 30, 30, 30, 30, 29, 31, 31, 31, 31, 31, 31)


class UnknownDate(Exception):
    pass


def _pick(script, roman, devanagari, ranjana):
    if script == "roman":
        return roman
    if script == "devanagari":
        return devanagari
    if script == "ranjana":
        return ranjana
    raise ValueError(f"unknown script {script!r}")


def _indexed_name(index, script, roman, devanagari, ranjana):
    names = _pick(script, roman, devanagari, ranjana)
    return names[index - 1]


def _month_label(month, month_type, skipped_month, script):
    if month_type == 3:
        return _pick(script, *_SCRIPTS["anala"])
    if month_type == 4:
        return f"{_indexed_name(month, script, MONTHS, MONTHS_DEVANAGARI, MONTHS_RANJANA)}-{_indexed_name(skipped_month, script, MONTHS, MONTHS_DEVANAGARI, MONTHS_RANJANA)}"
    return _indexed_name(month, script, MONTHS, MONTHS_DEVANAGARI, MONTHS_RANJANA)


def _script_digits(value, script):
    return str(value).translate(str.maketrans("0123456789", _DIGITS[script]))


def lunar_text(value, script="roman"):
    month = _month_label(value.month, value.month_type, value.skipped_month, script)
    paksha = _pick(script, *_SCRIPTS[value.paksha])
    if value.tithi == 15:
        tithi = _pick(script, *_SCRIPTS["punhi" if value.paksha == "thwa" else "amai"])
    else:
        tithi = _indexed_name(value.tithi, script, TITHIS, TITHIS_DEVANAGARI, TITHIS_RANJANA)
    if script == "roman":
        return f"NS {value.year} {month} {paksha} {tithi}"
    return f"{_ERAS[script]} {_script_digits(value.year, script)} {month} {paksha} {tithi}"


def _gregorian_leap(year):
    return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)


def solar_leap(year):
    return _gregorian_leap(year + 880)


def solar_month_length(year, month):
    if not isinstance(month, int) or not 1 <= month <= 12:
        raise ValueError("month must be 1..12")
    length = _SOLAR_LENGTHS[month - 1]
    return length + 1 if month == 6 and solar_leap(year) else length


@dataclass(frozen=True)
class SolarDate:
    gregorian: date
    year: int
    month: int
    day: int

    @property
    def weekday(self):
        return WEEKDAYS[(self.gregorian.weekday() + 1) % 7]

    def text(self, script="roman"):
        name = _indexed_name(self.month, script, MONTHS, MONTHS_DEVANAGARI, MONTHS_RANJANA)
        if script == "roman":
            return f"NS {self.year} {name} {self.day}"
        return f"{_ERAS[script]} {_script_digits(self.year, script)} {name} {_script_digits(self.day, script)}"


def solar_from_gregorian(year, month, day):
    civil = date(year, month, day)
    ns_year = civil.year - 879 if (civil.month > 10 or (civil.month == 10 and civil.day >= 20)) else civil.year - 880
    offset = (civil - date(ns_year + 879, 10, 20)).days
    for index in range(12):
        ns_month = index + 1
        length = solar_month_length(ns_year, ns_month)
        if offset < length:
            return SolarDate(civil, ns_year, ns_month, offset + 1)
        offset -= length
    raise RuntimeError(f"solar year {ns_year} does not contain {civil}")


def solar_from_parts(year, month, day):
    if not isinstance(month, int) or not 1 <= month <= 12:
        raise ValueError("month must be 1..12")
    length = solar_month_length(year, month)
    if not isinstance(day, int) or not 1 <= day <= length:
        raise UnknownDate(f"no solar Nepal Sambat date {year}-{month}-{day}")
    offset = sum(solar_month_length(year, index) for index in range(1, month)) + day - 1
    return SolarDate(date(year + 879, 10, 20) + timedelta(days=offset), year, month, day)
