import assert from "node:assert/strict"
import test from "node:test"
import { format } from "../src/nepal-sambat.ts"
import { fromGregorian } from "../src/nepal-sambat.ts"
import { formatSolar, solarFromGregorian, solarFromParts, solarLeap, solarMonthLength, UnknownDate } from "../src/solar.ts"

test("solar anchors match the Ruby calendar", () => {
  const newYear = solarFromGregorian(2026, 10, 20)
  assert.equal(formatSolar(newYear), "NS 1147 Kachhalā 1")
  assert.equal(newYear.month, 1)
  assert.equal(newYear.day, 1)
  assert.equal(newYear.weekday, "tuesday")

  assert.equal(formatSolar(solarFromGregorian(2026, 10, 19)), "NS 1146 Kaulā 31")
  assert.equal(formatSolar(solarFromGregorian(2026, 11, 19)), "NS 1147 Thinlā 1")
  assert.equal(formatSolar(solarFromGregorian(2026, 11, 18)), "NS 1147 Kachhalā 30")

  const thinla = solarFromGregorian(2026, 12, 17)
  assert.equal(formatSolar(thinla), "NS 1147 Thinlā 29")
  assert.equal(thinla.year, 1147)
  assert.equal(thinla.month, 2)
  assert.equal(thinla.day, 29)
  assert.equal(thinla.weekday, "thursday")
  assert.equal(formatSolar(thinla, "devanagari"), "ने.सं. ११४७ थिंला २९")
  assert.equal(formatSolar(thinla, "ranjana"), "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑑒𑑙")
  assert.throws(() => formatSolar(thinla, "newar" as "roman"), /unknown script/)
})

test("the leap day lands in Chaulā", () => {
  assert.equal(solarLeap(1144), true)
  assert.equal(solarLeap(1147), false)
  assert.equal(solarMonthLength(1144, 6), 30)
  assert.equal(solarMonthLength(1147, 6), 29)
  assert.equal(formatSolar(solarFromGregorian(2024, 3, 17)), "NS 1144 Chillā 30")
  assert.equal(formatSolar(solarFromGregorian(2024, 3, 18)), "NS 1144 Chaulā 1")
  assert.equal(formatSolar(solarFromGregorian(2024, 4, 16)), "NS 1144 Chaulā 30")
  assert.equal(formatSolar(solarFromGregorian(2027, 3, 18)), "NS 1147 Chillā 30")
  assert.equal(formatSolar(solarFromGregorian(2027, 3, 19)), "NS 1147 Chaulā 1")
  assert.equal(formatSolar(solarFromGregorian(2024, 4, 17)), "NS 1144 Bachhalā 1")
  assert.equal(formatSolar(solarFromGregorian(2027, 4, 17)), "NS 1147 Bachhalā 1")
})

test("every civil day in a common year and a leap year round-trips", () => {
  for (const year of [1147, 1144, 0]) {
    const start = solarFromParts(year, 1, 1)
    const finish = solarFromParts(year + 1, 1, 1)
    let y = start.gregorianYear
    let m = start.gregorianMonth
    let d = start.gregorianDay
    const end = stamp(finish.gregorianYear, finish.gregorianMonth, finish.gregorianDay)
    let count = 0
    while (stamp(y, m, d) < end) {
      const solar = solarFromGregorian(y, m, d)
      const restored = solarFromParts(solar.year, solar.month, solar.day)
      assert.equal(solar.year, year, `${y}-${m}-${d}`)
      assert.equal(stamp(restored.gregorianYear, restored.gregorianMonth, restored.gregorianDay), stamp(y, m, d))
      ;[y, m, d] = nextDay(y, m, d)
      count += 1
    }
    assert.equal(count, solarLeap(year) ? 366 : 365)
  }
})

test("a missing day and a bad month are rejected", () => {
  assert.throws(() => solarFromParts(1147, 6, 30), UnknownDate)
  assert.throws(() => solarFromParts(1147, 1, 0), UnknownDate)
  assert.throws(() => solarFromParts(1147, 13, 1), /month must be 1\.\.12/)
})

test("the epoch and the century leaps match Ruby", () => {
  assert.equal(formatSolar(solarFromGregorian(879, 10, 20)), "NS 0 Kachhalā 1")
  assert.equal(solarLeap(1120), true)
  assert.equal(solarLeap(1020), false)
})

test("lunar Newa and Devanagari names match Ruby", () => {
  const date = fromGregorian(2026, 12, 17)
  assert.equal(format(date), "NS 1147 Thinlā Thwa Aṣṭamī")
  assert.equal(format(date, "devanagari"), "ने.सं. ११४७ थिंला थ्व अष्टमी")
  assert.equal(format(date, "ranjana"), "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑐠𑑂𑐰𑑅 𑐀𑐲𑑂𑐚𑐩𑐷")
  assert.equal(format(fromGregorian(2026, 5, 17), "ranjana").includes("𑐀𑐣𑐮𑐵"), true)
  const nhanla = format(fromGregorian(1983, 1, 20), "ranjana")
  assert.equal(nhanla.includes("𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵-𑐳𑐶𑐮𑐵"), true)
})

function stamp(year: number, month: number, day: number): number {
  return year * 10000 + month * 100 + day
}

function nextDay(year: number, month: number, day: number): [number, number, number] {
  const leap = year % 4 === 0 && (year % 100 !== 0 || year % 400 === 0)
  const lengths = [31, leap ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  if (day < (lengths[month - 1] ?? 0)) return [year, month, day + 1]
  if (month < 12) return [year, month + 1, 1]
  return [year + 1, 1, 1]
}
