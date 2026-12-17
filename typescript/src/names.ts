// Roman, Devanagari, and Unicode Newa (Prachalit) names. The :ranjana symbol in
// the Ruby gem is this Newa encoding. Ranjana calligraphy is not a separate block.

export type Script = "roman" | "devanagari" | "ranjana"

const MONTHS_ROMAN = [
  "Kachhalā", "Thinlā", "Pohelā", "Sillā", "Chillā", "Chaulā",
  "Bachhalā", "Tachhalā", "Dillā", "Gunlā", "Yanlā", "Kaulā",
]
const MONTHS_DEVANAGARI = [
  "कछला", "थिंला", "पोहेला", "सिल्ला", "चिल्ला", "चौला",
  "बछला", "तछला", "दिल्ला", "गुंला", "ञला", "कौला",
]
const MONTHS_RANJANA = [
  "𑐎𑐕𑐮𑐵", "𑐠𑐶𑑄𑐮𑐵", "𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵", "𑐳𑐶𑐮𑐵", "𑐔𑐶𑐮𑐵", "𑐔𑑁𑐮𑐵",
  "𑐧𑐕𑐮𑐵", "𑐟𑐕𑐮𑐵", "𑐡𑐶𑐮𑐵", "𑐐𑐸𑑄𑐮𑐵", "𑐫𑑄𑐮𑐵", "𑐎𑑁𑐮𑐵",
]
const TITHIS_ROMAN = [
  "Pāru", "Dvitīyā", "Tṛtīyā", "Caturthī", "Pañcamī", "Ṣaṣṭhī",
  "Saptamī", "Aṣṭamī", "Navamī", "Daśamī", "Ekādaśī", "Dvādaśī",
  "Trayodaśī", "Caturdaśī",
]
const TITHIS_DEVANAGARI = [
  "पारु", "द्वितीया", "तृतीया", "चतुर्थी", "पञ्चमी", "षष्ठी", "सप्तमी",
  "अष्टमी", "नवमी", "दशमी", "एकादशी", "द्वादशी", "त्रयोदशी", "चतुर्दशी",
]
const TITHIS_RANJANA = [
  "𑐥𑐵𑐬𑐸", "𑐡𑑂𑐰𑐶𑐟𑐷𑐫𑐵", "𑐟𑐺𑐟𑐷𑐫𑐵", "𑐔𑐟𑐸𑐬𑑂𑐠𑐷", "𑐥𑐘𑑂𑐔𑐩𑐷", "𑐲𑐲𑑂𑐛𑐷", "𑐳𑐥𑑂𑐟𑐩𑐷",
  "𑐀𑐲𑑂𑐚𑐩𑐷", "𑐣𑐰𑐩𑐷", "𑐡𑐱𑐩𑐷", "𑐊𑐎𑐵𑐡𑐱𑐷", "𑐡𑑂𑐰𑐵𑐡𑐱𑐷", "𑐟𑑂𑐬𑐫𑑀𑐡𑐱𑐷", "𑐔𑐟𑐸𑐬𑑂𑐡𑐱𑐷",
]

const ANALA = { roman: "Analā", devanagari: "अनला", ranjana: "𑐀𑐣𑐮𑐵" }
const PUNHI = { roman: "Punhi", devanagari: "पुन्हि", ranjana: "𑐥𑐸𑐣𑑂𑐴𑐶" }
const AMAI = { roman: "Āmai", devanagari: "आमै", ranjana: "𑐁𑐩𑐿" }
const THWA = { roman: "Thwa", devanagari: "थ्व", ranjana: "𑐠𑑂𑐰𑑅" }
const GA = { roman: "Gā", devanagari: "गा", ranjana: "𑐐𑐵𑑅" }
const ERA = { devanagari: "ने.सं.", ranjana: "𑐣𑐾.𑐳𑑄" }
const DIGITS = {
  devanagari: [..."०१२३४५६७८९"],
  ranjana: [..."𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙"],
}

function pick<T>(script: Script, roman: T, devanagari: T, ranjana: T): T {
  switch (script) {
    case "roman": return roman
    case "devanagari": return devanagari
    case "ranjana": return ranjana
    default: throw new Error(`unknown script ${script}`)
  }
}

export function monthName(index: number, script: Script): string {
  const name = pick(script, MONTHS_ROMAN, MONTHS_DEVANAGARI, MONTHS_RANJANA)[index - 1]
  if (!name) throw new Error(`month ${index} is outside 1..12`)
  return name
}

export function monthLabel(month: number, monthType: number, skippedMonth: number | null, script: Script): string {
  if (monthType === 3) return pick(script, ANALA.roman, ANALA.devanagari, ANALA.ranjana)
  if (monthType === 4) return `${monthName(month, script)}-${monthName(skippedMonth ?? 0, script)}`
  return monthName(month, script)
}

export function tithiName(paksha: "thwa" | "ga", tithi: number, script: Script): string {
  if (tithi === 15) {
    const full = paksha === "thwa" ? PUNHI : AMAI
    return pick(script, full.roman, full.devanagari, full.ranjana)
  }
  const name = pick(script, TITHIS_ROMAN, TITHIS_DEVANAGARI, TITHIS_RANJANA)[tithi - 1]
  if (!name) throw new Error(`tithi ${tithi} is outside 1..15`)
  return name
}

export function pakshaName(paksha: "thwa" | "ga", script: Script): string {
  const full = paksha === "thwa" ? THWA : GA
  return pick(script, full.roman, full.devanagari, full.ranjana)
}

export function digits(value: number, script: "devanagari" | "ranjana"): string {
  const alphabet = DIGITS[script]
  return [...String(value)].map((digit) => alphabet[Number(digit)] ?? digit).join("")
}

export function lunarText(date: {
  year: number
  month: number
  monthType: number
  skippedMonth: number | null
  paksha: "thwa" | "ga"
  tithi: number
}, script: Script = "roman"): string {
  const month = monthLabel(date.month, date.monthType, date.skippedMonth, script)
  const paksha = pakshaName(date.paksha, script)
  const tithi = tithiName(date.paksha, date.tithi, script)
  if (script === "roman") return `NS ${date.year} ${month} ${paksha} ${tithi}`
  return `${ERA[script]} ${digits(date.year, script)} ${month} ${paksha} ${tithi}`
}

export function solarText(year: number, month: number, day: number, script: Script = "roman"): string {
  const name = monthName(month, script)
  if (script === "roman") return `NS ${year} ${name} ${day}`
  return `${ERA[script]} ${digits(year, script)} ${name} ${digits(day, script)}`
}
