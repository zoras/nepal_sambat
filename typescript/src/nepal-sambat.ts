import { lunarText, type Script } from "./names.ts"

// Port of lib/nepal_sambat. Angles are degrees. Solar and lunar series take
// Terrestrial Time Julian Days. Meeus, Astronomical Algorithms, 2nd ed.

const J2000 = 2451545.0
const SYNODIC_MONTH = 29.530588861
const ELONGATION_RATE = 12.190749
const SIDEREAL_YEAR = 365.25636
const DEG = Math.PI / 180
const VRISHCHIKA = 210

// Meeus Table 47.A: D, M, M', F, coefficient in units of 1e-6 degree.
const LUNAR_TERMS: ReadonlyArray<readonly [number, number, number, number, number]> = [
  [0, 0, 1, 0, 6288774],
  [2, 0, -1, 0, 1274027],
  [2, 0, 0, 0, 658314],
  [0, 0, 2, 0, 213618],
  [0, 1, 0, 0, -185116],
  [0, 0, 0, 2, -114332],
  [2, 0, -2, 0, 58793],
  [2, -1, -1, 0, 57066],
  [2, 0, 1, 0, 53322],
  [2, -1, 0, 0, 45758],
  [0, 1, -1, 0, -40923],
  [1, 0, 0, 0, -34720],
  [0, 1, 1, 0, -30383],
  [2, 0, 0, -2, 15327],
  [0, 0, 1, 2, -12528],
  [0, 0, 1, -2, 10980],
  [4, 0, -1, 0, 10675],
  [0, 0, 3, 0, 10034],
  [4, 0, -2, 0, 8548],
  [2, 1, -1, 0, -7888],
  [2, 1, 0, 0, -6766],
  [1, 0, -1, 0, -5163],
  [1, 1, 0, 0, 4987],
  [2, -1, 1, 0, 4036],
  [2, 0, 2, 0, 3994],
  [4, 0, 0, 0, 3861],
  [2, 0, -3, 0, 3665],
  [0, 1, -2, 0, -2689],
  [2, 0, -1, 2, -2602],
  [2, -1, -2, 0, 2390],
  [1, 0, 1, 0, -2348],
  [2, -2, 0, 0, 2236],
  [0, 1, 2, 0, -2120],
  [0, 2, 0, 0, -2069],
  [2, -2, -1, 0, 2048],
  [2, 0, 1, -2, -1773],
  [2, 0, 0, 2, -1595],
  [4, -1, -1, 0, 1215],
  [0, 0, 2, 2, -1110],
  [3, 0, -1, 0, -892],
  [2, 1, 1, 0, -810],
  [4, -1, -2, 0, 759],
  [0, 2, -1, 0, -713],
  [2, 2, -1, 0, -700],
  [2, 1, -2, 0, 691],
  [2, -1, 0, -2, 596],
  [4, 0, 1, 0, 549],
  [0, 0, 4, 0, 537],
  [4, -1, 0, 0, 520],
  [1, 0, -2, 0, -487],
  [2, 1, 0, -2, -399],
  [0, 0, 2, -2, -381],
  [1, 1, 1, 0, 351],
  [3, 0, -2, 0, -340],
  [4, 0, -3, 0, 330],
  [2, -1, 2, 0, 327],
  [0, 2, 1, 0, -323],
  [1, 1, -1, 0, 299],
  [2, 0, 3, 0, 294],
]

const MONTHS = [
  "Kachhalā", "Thinlā", "Pohelā", "Sillā", "Chillā", "Chaulā",
  "Bachhalā", "Tachhalā", "Dillā", "Gunlā", "Yanlā", "Kaulā",
]
const TITHIS = [
  "Pāru", "Dvitīyā", "Tṛtīyā", "Caturthī", "Pañcamī", "Ṣaṣṭhī",
  "Saptamī", "Aṣṭamī", "Navamī", "Daśamī", "Ekādaśī", "Dvādaśī",
  "Trayodaśī", "Caturdaśī",
]
const WEEKDAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]

const KATHMANDU = { latitude: 27.7172, longitude: 85.324, elevation: 1400, utcOffset: 5.75 }

export type { Script }

export type NepalSambatDate = {
  year: number
  month: number
  monthName: string
  monthType: number
  paksha: "thwa" | "ga"
  tithi: number
  tithiName: string
  tithiType: number
  lunarDay: number
  weekday: string
  skippedMonth: number | null
  skippedMonthName: string | null
  anala: boolean
  nhanla: boolean
}

function mod(value: number, period: number): number {
  return ((value % period) + period) % period
}

function wrap360(degrees: number): number {
  return mod(degrees, 360)
}

function sind(degrees: number): number {
  return Math.sin(wrap360(degrees) * DEG)
}

function cosd(degrees: number): number {
  return Math.cos(wrap360(degrees) * DEG)
}

function julianDay(year: number, month: number, day: number): number {
  if (month <= 2) {
    year -= 1
    month += 12
  }
  const a = Math.floor(year / 100)
  const b = 2 - a + Math.floor(a / 4)
  return Math.floor(365.25 * (year + 4716)) + Math.floor(30.6001 * (month + 1)) + day + b - 1524.5
}

function civil(jd: number): [number, number, number] {
  const z = Math.floor(jd + 0.5)
  const f = jd + 0.5 - z
  let a = z
  if (z >= 2299161) {
    const alpha = Math.floor((z - 1867216.25) / 36524.25)
    a = z + 1 + alpha - Math.floor(alpha / 4)
  }
  const b = a + 1524
  const c = Math.floor((b - 122.1) / 365.25)
  const d = Math.floor(365.25 * c)
  const e = Math.floor((b - d) / 30.6001)
  const day = b - d - Math.floor(30.6001 * e) + f
  const month = e < 14 ? e - 1 : e - 13
  const year = month > 2 ? c - 4716 : c - 4715
  return [year, month, day]
}

function deltaT(decimalYear: number): number {
  const y = decimalYear
  if (y < -500) {
    const u = (y - 1820) / 100
    return -20 + 32 * u * u
  }
  if (y < 500) {
    const u = y / 100
    return 10583.6 - 1014.41 * u + 33.78311 * u ** 2 - 5.952053 * u ** 3 -
      0.1798452 * u ** 4 + 0.022174192 * u ** 5 + 0.0090316521 * u ** 6
  }
  if (y < 1600) {
    const u = (y - 1000) / 100
    return 1574.2 - 556.01 * u + 71.23472 * u ** 2 + 0.319781 * u ** 3 -
      0.8503463 * u ** 4 - 0.005050998 * u ** 5 + 0.0083572073 * u ** 6
  }
  if (y < 1700) {
    const t = y - 1600
    return 120 - 0.9808 * t - 0.01532 * t ** 2 + t ** 3 / 7129
  }
  if (y < 1800) {
    const t = y - 1700
    return 8.83 + 0.1603 * t - 0.0059285 * t ** 2 + 0.00013336 * t ** 3 - t ** 4 / 1174000
  }
  if (y < 1860) {
    const t = y - 1800
    return 13.72 - 0.332447 * t + 0.0068612 * t ** 2 + 0.0041116 * t ** 3 -
      0.00037436 * t ** 4 + 0.0000121272 * t ** 5 - 0.0000001699 * t ** 6 + 0.000000000875 * t ** 7
  }
  if (y < 1900) {
    const t = y - 1860
    return 7.62 + 0.5737 * t - 0.251754 * t ** 2 + 0.01680668 * t ** 3 -
      0.0004473624 * t ** 4 + t ** 5 / 233174
  }
  if (y < 1920) {
    const t = y - 1900
    return -2.79 + 1.494119 * t - 0.0598939 * t ** 2 + 0.0061966 * t ** 3 - 0.000197 * t ** 4
  }
  if (y < 1941) {
    const t = y - 1920
    return 21.2 + 0.84493 * t - 0.0761 * t ** 2 + 0.0020936 * t ** 3
  }
  if (y < 1961) {
    const t = y - 1950
    return 29.07 + 0.407 * t - t ** 2 / 233 + t ** 3 / 2547
  }
  if (y < 1986) {
    const t = y - 1975
    return 45.45 + 1.067 * t - t ** 2 / 260 - t ** 3 / 718
  }
  if (y < 2005) {
    const t = y - 2000
    return 63.86 + 0.3345 * t - 0.060374 * t ** 2 + 0.0017275 * t ** 3 + 0.000651814 * t ** 4 + 0.00002373599 * t ** 5
  }
  if (y < 2050) {
    const t = y - 2000
    return 62.92 + 0.32217 * t + 0.005589 * t ** 2
  }
  if (y < 2150) {
    const u = (y - 1820) / 100
    return -20 + 32 * u * u - 0.5628 * (2150 - y)
  }
  const u = (y - 1820) / 100
  return -20 + 32 * u * u
}

function decimalYear(jd: number): number {
  const [year, month, day] = civil(jd)
  return year + (month - 0.5) / 12 + (day - 1) / 365.25
}

function utToTt(jdUt: number): number {
  return jdUt + deltaT(decimalYear(jdUt)) / 86400
}

function ttToUt(jdTt: number): number {
  return jdTt - deltaT(decimalYear(jdTt)) / 86400
}

function solarLongitude(jdTt: number): number {
  const t = (jdTt - J2000) / 36525
  const l0 = wrap360(280.46646 + 36000.76983 * t + 0.0003032 * t * t)
  const m = wrap360(357.52911 + 35999.05029 * t - 0.0001537 * t * t)
  const c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * sind(m) +
    (0.019993 - 0.000101 * t) * sind(2 * m) +
    0.000289 * sind(3 * m)
  const omega = 125.04 - 1934.136 * t
  return wrap360(l0 + c - 0.00569 - 0.00478 * sind(omega))
}

function lunarLongitude(jdTt: number): number {
  const t = (jdTt - J2000) / 36525
  const t2 = t * t
  const t3 = t2 * t
  const t4 = t3 * t
  const lp = wrap360(218.3164477 + 481267.88123421 * t - 0.0015786 * t2 + t3 / 538841 - t4 / 65194000)
  const d = wrap360(297.8501921 + 445267.1114034 * t - 0.0018819 * t2 + t3 / 545868 - t4 / 113065000)
  const m = wrap360(357.5291092 + 35999.0502909 * t - 0.0001536 * t2 + t3 / 24490000)
  const mp = wrap360(134.9633964 + 477198.8675055 * t + 0.0087414 * t2 + t3 / 69699 - t4 / 14712000)
  const f = wrap360(93.272095 + 483202.0175233 * t - 0.0036539 * t2 - t3 / 3526000 + t4 / 863310000)
  const e = 1 - 0.002516 * t - 0.0000074 * t2
  const e2 = e * e
  let sigma = 0
  for (const [cd, cm, cmp, cf, coef] of LUNAR_TERMS) {
    const factor = Math.abs(cm) === 1 ? e : Math.abs(cm) === 2 ? e2 : 1
    sigma += coef * factor * sind(cd * d + cm * m + cmp * mp + cf * f)
  }
  sigma += 3958 * sind(119.75 + 131.849 * t)
  sigma += 1962 * sind(lp - f)
  sigma += 318 * sind(53.09 + 479264.29 * t)
  return wrap360(lp + sigma / 1000000)
}

function nutationLongitude(jdTt: number): number {
  const t = (jdTt - J2000) / 36525
  return -0.00478 * sind(125.04452 - 1934.136261 * t)
}

function apparentLunarLongitude(jdTt: number): number {
  return wrap360(lunarLongitude(jdTt) + nutationLongitude(jdTt))
}

function lahiriAyanamsa(jdTt: number): number {
  const t = (jdTt - J2000) / 36525
  return 23.85709233 + (5028.796195 * t + 1.1054348 * t * t) / 3600
}

function siderealSolarLongitude(jdTt: number): number {
  return wrap360(solarLongitude(jdTt) - lahiriAyanamsa(jdTt))
}

function signedElongation(jdTt: number): number {
  const angle = wrap360(apparentLunarLongitude(jdTt) - solarLongitude(jdTt))
  return angle > 180 ? angle - 360 : angle
}

function elongation(jdTt: number): number {
  return wrap360(apparentLunarLongitude(jdTt) - solarLongitude(jdTt))
}

function sunriseJdUt(year: number, month: number, day: number): number {
  const noonUtDay = day + (12 - KATHMANDU.utcOffset) / 24
  const jdNoon = julianDay(year, month, noonUtDay)
  const dt = deltaT(year + (month - 0.5) / 12)
  const n = Math.round(jdNoon - J2000 - 0.0009 + dt / 86400)
  const jStar = n + 0.0009 - KATHMANDU.longitude / 360
  const meanAnomaly = wrap360(357.5291 + 0.98560028 * jStar)
  const equation = 1.9148 * sind(meanAnomaly) + 0.02 * sind(2 * meanAnomaly) + 0.0003 * sind(3 * meanAnomaly)
  const lam = wrap360(meanAnomaly + equation + 180 + 102.9372)
  const jTransit = J2000 + jStar + 0.0053 * sind(meanAnomaly) - 0.0069 * sind(2 * lam)
  const sinDec = sind(lam) * sind(23.4397)
  const cosDec = Math.cos(Math.asin(sinDec))
  const cosHour = (sind(-(0.833 + 0.0353 * Math.sqrt(KATHMANDU.elevation))) - sind(KATHMANDU.latitude) * sinDec) /
    (cosd(KATHMANDU.latitude) * cosDec)
  const hourAngle = Math.acos(Math.min(1, Math.max(-1, cosHour))) / DEG
  return jTransit - hourAngle / 360
}

function refineNewMoon(jdTt: number): number {
  let previous = jdTt
  let previousElongation = signedElongation(previous)
  let current = previous - previousElongation / ELONGATION_RATE
  for (let i = 0; i < 20; i++) {
    const currentElongation = signedElongation(current)
    if (Math.abs(currentElongation) < 1e-8) return current
    const slope = (currentElongation - previousElongation) / (current - previous)
    if (Math.abs(slope) < 1e-12) break
    const next = current - currentElongation / slope
    previous = current
    previousElongation = currentElongation
    current = next
  }
  return current
}

function lunationBounds(jdTt: number): [number, number] {
  const phase = elongation(jdTt)
  let previous = refineNewMoon(jdTt - (phase / 360) * SYNODIC_MONTH)
  while (previous > jdTt + 1e-8) previous = refineNewMoon(previous - SYNODIC_MONTH)
  let next = refineNewMoon(previous + SYNODIC_MONTH)
  while (next <= jdTt + 1e-8) next = refineNewMoon(next + SYNODIC_MONTH)
  return [previous, next]
}

function lunarDayNumber(phaseDegrees: number): number {
  return Math.min(Math.max(Math.floor(phaseDegrees / 12), 0), 29) + 1
}

function tithiType(today: number, yesterday: number): number {
  const step = mod(today - yesterday, 30)
  if (step === 0) return 8
  if (step === 2) return 9
  return 0
}

function monthNumber(rashi: number): number {
  return mod(rashi - 7, 12) + 1
}

function resolveMonth(siderealStart: number, siderealEnd: number): { number: number; type: number; skipped: number | null } {
  const rashiStart = mod(Math.floor(siderealStart / 30), 12)
  const rashiEnd = mod(Math.floor(siderealEnd / 30), 12)
  const sankrantis = mod(rashiEnd - rashiStart, 12)
  if (sankrantis === 0) {
    return { number: monthNumber(mod(rashiStart + 1, 12)), type: 3, skipped: null }
  }
  if (sankrantis === 2) {
    return { number: monthNumber(mod(rashiStart + 1, 12)), type: 4, skipped: monthNumber(rashiEnd) }
  }
  return { number: monthNumber(rashiEnd), type: 0, skipped: null }
}

function nsYear(siderealEnd: number, endingNewMoonTt: number): number {
  const traveled = mod(siderealEnd - VRISHCHIKA, 360)
  const sankrantiTt = endingNewMoonTt - (traveled / 360) * SIDEREAL_YEAR
  return civil(ttToUt(sankrantiTt))[0] - 879
}

function romanMonth(index: number): string {
  const name = MONTHS[index - 1]
  if (!name) throw new Error(`month ${index} is outside 1..12`)
  return name
}

function tithiName(paksha: "thwa" | "ga", tithi: number): string {
  if (tithi === 15) return paksha === "thwa" ? "Punhi" : "Āmai"
  const name = TITHIS[tithi - 1]
  if (!name) throw new Error(`tithi ${tithi} is outside 1..15`)
  return name
}

function previousCivil(year: number, month: number, day: number): [number, number, number] {
  const [y, m, d] = civil(julianDay(year, month, day) - 1)
  return [y, m, Math.round(d)]
}

function observe(year: number, month: number, day: number) {
  const sunriseUt = sunriseJdUt(year, month, day)
  const sunriseTt = utToTt(sunriseUt)
  const lunarDay = lunarDayNumber(elongation(sunriseTt))
  const [previousMoon, nextMoon] = lunationBounds(sunriseTt)
  const resolved = resolveMonth(siderealSolarLongitude(previousMoon), siderealSolarLongitude(nextMoon))
  const paksha: "thwa" | "ga" = lunarDay <= 15 ? "thwa" : "ga"
  const weekday = WEEKDAYS[mod(Math.floor(julianDay(year, month, day) + 1.5), 7)]
  return {
    year: nsYear(siderealSolarLongitude(nextMoon), nextMoon),
    month: resolved.number,
    monthType: resolved.type,
    paksha,
    tithi: paksha === "thwa" ? lunarDay : lunarDay - 15,
    lunarDay,
    weekday,
    skipped: resolved.skipped,
  }
}

export function fromGregorian(year: number, month: number, day: number): NepalSambatDate {
  const today = observe(year, month, day)
  const [py, pm, pd] = previousCivil(year, month, day)
  const yesterday = observe(py, pm, pd)
  const type = tithiType(today.lunarDay, yesterday.lunarDay)
  const monthName = today.monthType === 3
    ? "Analā"
    : today.monthType === 4
      ? `${romanMonth(today.month)}-${romanMonth(today.skipped ?? 0)}`
      : romanMonth(today.month)
  return {
    year: today.year,
    month: today.month,
    monthName,
    monthType: today.monthType,
    paksha: today.paksha,
    tithi: today.tithi,
    tithiName: tithiName(today.paksha, today.tithi),
    tithiType: type,
    lunarDay: today.lunarDay,
    weekday: today.weekday ?? "sunday",
    skippedMonth: today.skipped,
    skippedMonthName: today.skipped == null ? null : romanMonth(today.skipped),
    anala: today.monthType === 3,
    nhanla: today.monthType === 4,
  }
}

export function format(date: NepalSambatDate, script: Script = "roman"): string {
  return lunarText(date, script)
}
