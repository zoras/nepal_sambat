// Fixed solar Nepal Sambat. Year N begins on 20 October of Gregorian year N+879.
// Chaulā gains the leap day when Gregorian year N+880 is a leap year.

import { solarText, type Script } from "./names.ts"

const MONTH_LENGTHS = [30, 30, 30, 30, 30, 29, 31, 31, 31, 31, 31, 31]
const WEEKDAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]

export class UnknownDate extends Error {}

export type SolarDate = {
  year: number
  month: number
  day: number
  weekday: string
  gregorianYear: number
  gregorianMonth: number
  gregorianDay: number
}

function gregorianLeap(year: number): boolean {
  return year % 4 === 0 && (year % 100 !== 0 || year % 400 === 0)
}

export function solarLeap(year: number): boolean {
  return gregorianLeap(year + 880)
}

export function solarMonthLength(year: number, month: number): number {
  const length = MONTH_LENGTHS[month - 1]
  if (length === undefined) throw new Error("month must be 1..12")
  return month === 6 && solarLeap(year) ? length + 1 : length
}

// Proleptic Gregorian day count, the same rule Ruby's Date uses before 1582.
// Howard Hinnant's public-domain civil calendar algorithms.
function daysFromCivil(year: number, month: number, day: number): number {
  const shifted = year - (month <= 2 ? 1 : 0)
  const era = Math.trunc((shifted >= 0 ? shifted : shifted - 399) / 400)
  const yoe = shifted - era * 400
  const doy = Math.trunc((153 * (month + (month > 2 ? -3 : 9)) + 2) / 5) + day - 1
  const doe = yoe * 365 + Math.trunc(yoe / 4) - Math.trunc(yoe / 100) + doy
  return era * 146097 + doe - 719468
}

function civilFromDays(serial: number): [number, number, number] {
  const z = serial + 719468
  const era = Math.trunc((z >= 0 ? z : z - 146096) / 146097)
  const doe = z - era * 146097
  const yoe = Math.trunc((doe - Math.trunc(doe / 1460) + Math.trunc(doe / 36524) - Math.trunc(doe / 146096)) / 365)
  const year = yoe + era * 400
  const doy = doe - (365 * yoe + Math.trunc(yoe / 4) - Math.trunc(yoe / 100))
  const mp = Math.trunc((5 * doy + 2) / 153)
  const day = doy - Math.trunc((153 * mp + 2) / 5) + 1
  const month = mp + (mp < 10 ? 3 : -9)
  return [year + (month <= 2 ? 1 : 0), month, day]
}

function addDays(year: number, month: number, day: number, offset: number): [number, number, number] {
  return civilFromDays(daysFromCivil(year, month, day) + offset)
}

function weekdayName(year: number, month: number, day: number): string {
  const index = (daysFromCivil(year, month, day) + 4) % 7
  return WEEKDAYS[(index + 7) % 7] ?? "sunday"
}

function build(year: number, month: number, day: number, nsYear: number, nsMonth: number, nsDay: number): SolarDate {
  return {
    year: nsYear,
    month: nsMonth,
    day: nsDay,
    weekday: weekdayName(year, month, day),
    gregorianYear: year,
    gregorianMonth: month,
    gregorianDay: day,
  }
}

export function solarFromGregorian(year: number, month: number, day: number): SolarDate {
  const nsYear = month > 10 || (month === 10 && day >= 20) ? year - 879 : year - 880
  let offset = daysFromCivil(year, month, day) - daysFromCivil(nsYear + 879, 10, 20)
  for (let index = 0; index < MONTH_LENGTHS.length; index += 1) {
    const nsMonth = index + 1
    const length = solarMonthLength(nsYear, nsMonth)
    if (offset < length) return build(year, month, day, nsYear, nsMonth, offset + 1)
    offset -= length
  }
  throw new Error(`solar year ${nsYear} does not contain ${year}-${month}-${day}`)
}

export function solarFromParts(year: number, month: number, day: number): SolarDate {
  if (!Number.isInteger(month) || month < 1 || month > 12) throw new Error("month must be 1..12")
  const length = solarMonthLength(year, month)
  if (!Number.isInteger(day) || day < 1 || day > length) {
    throw new UnknownDate(`no solar Nepal Sambat date ${year}-${month}-${day}`)
  }
  let offset = day - 1
  for (let index = 1; index < month; index += 1) offset += solarMonthLength(year, index)
  const [gy, gm, gd] = addDays(year + 879, 10, 20, offset)
  return build(gy, gm, gd, year, month, day)
}

export function formatSolar(date: SolarDate, script: Script = "roman"): string {
  return solarText(date.year, date.month, date.day, script)
}
