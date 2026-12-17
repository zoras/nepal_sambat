import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import test from "node:test"
import { fromGregorian } from "../src/nepal-sambat.ts"

type Row = {
  gregorian: string
  year?: number
  month?: number
  month_name?: string
  month_type?: number
  paksha?: string
  tithi?: number
  tithi_name?: string
  tithi_type?: number
  weekday?: string
  skipped_month_name?: string
  anala?: boolean
  nhanla?: boolean
}

const rows = JSON.parse(readFileSync(new URL("../../test/fixtures/golden_dates.json", import.meta.url), "utf8")) as Row[]

test("golden dates match the Ruby fixture", () => {
  for (const row of rows) {
    const [year, month, day] = row.gregorian.split("-").map(Number)
    const date = fromGregorian(year, month, day)
    if ("year" in row) assert.equal(date.year, row.year, row.gregorian)
    if ("month" in row) assert.equal(date.month, row.month, row.gregorian)
    if ("month_name" in row) assert.equal(date.monthName, row.month_name, row.gregorian)
    if ("month_type" in row) assert.equal(date.monthType, row.month_type, row.gregorian)
    if ("paksha" in row) assert.equal(date.paksha, row.paksha, row.gregorian)
    if ("tithi" in row) assert.equal(date.tithi, row.tithi, row.gregorian)
    if ("tithi_name" in row) assert.equal(date.tithiName, row.tithi_name, row.gregorian)
    if ("tithi_type" in row) assert.equal(date.tithiType, row.tithi_type, row.gregorian)
    if ("weekday" in row) assert.equal(date.weekday, row.weekday, row.gregorian)
    if ("skipped_month_name" in row) assert.equal(date.skippedMonthName, row.skipped_month_name, row.gregorian)
    if ("anala" in row) assert.equal(date.anala, row.anala, row.gregorian)
    if ("nhanla" in row) assert.equal(date.nhanla, row.nhanla, row.gregorian)
  }
})
