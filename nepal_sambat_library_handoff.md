# Nepal Sambat Calendar Library — Research & Implementation Handoff

**Target**: Ruby gem first (`nepal_sambat`), then ports to JS/Node, Go, etc.  
**Goal**: Accurate, automatic computation of all past, present, and future Nepal Sambat (NS) dates without hard-coded lookup tables.  
**Primary References**:
- Saunak Ranjitkar, *Nepal Sambat Algorithm: A scientific dissection* (PDF: https://nsapi.spiralogics.net/nsalgorithm.pdf)
- Jean Meeus, *Astronomical Algorithms* (2nd ed.)
- Wikipedia: https://en.wikipedia.org/wiki/Nepal_Sambat
- Live reference: https://www.nepalsambat.app/ (uses Ranjitkar’s method + Kathmandu sunrise)
- Existing implementations: .NET `NepalSambat` (Meeus-based), various JS packages that reference the same paper

**Current date context** (as of research): 17 December 2026 Gregorian = Thinlā Thwa Aṣṭamī, NS 1147 ≈ Poush 2, 2083 BS.

---

## 1. What Nepal Sambat Is

Nepal Sambat is a **lunisolar** calendar (lunar months synchronized to the solar year via intercalation). It is the traditional calendar of the Newar people of the Kathmandu Valley and was the official calendar of Nepal from its inception until the late 18th century. It has been revived for cultural use and is now printed alongside Bikram Sambat on official documents.

### Key Characteristics
- **Epoch**: Founded in 879 CE under King Rāghavadeva. Folklore attributes the start to the merchant Sankhadhar Sakhwa clearing public debts.  
  - Commonly cited: 20 October 879.  
  - Ranjitkar’s algorithm uses JD 2042404.5 ≈ 24 October 879 (slight variance exists; validate against known dates).
- **Year start**: Kachhalā Thwa Pāru (first day of the bright fortnight of the first month) — the day of **Mha Pūjā** during the Swanti / Tihar festival. Falls in late October or November Gregorian.
- **Type**: Lunisolar (amānta system — months end at the new moon / amāvasyā).
- **Normal year**: ~354 days (12 lunar months).  
- **Leap year**: +1 intercalary month (Analā / Adhik Māsa) → ~384 days.  
- **Rare reduced year**: Nhanlā / Kṣaya Māsa (month skipped) — occurs roughly every few decades.
- **Day**: Defined by the **tithi** in force at **local sunrise** (not midnight). A tithi is 12° of elongation between the Moon and Sun.
- **Location dependence**: Because tithi is evaluated at sunrise, the calendar is location-sensitive. Standard reference is **Kaal Bhairab / Hanuman Dhoka, Kathmandu** (≈ 27.7172° N, 85.3240° E).

### Contrast with Bikram Sambat (BS)
| Aspect          | Nepal Sambat (NS)          | Bikram Sambat (BS)              |
|-----------------|----------------------------|---------------------------------|
| Type            | Lunisolar                  | Sidereal solar                  |
| Month start     | New moon (amānta)          | Sankranti (Sun enters rāśi)     |
| Day             | Tithi at sunrise           | Sunrise-to-sunrise solar day    |
| Intercalation   | Analā / Nhanlā             | Variable month lengths (29–32)  |
| Year start      | ~Oct/Nov (Mha Pūjā)        | Mid-April (Baisakh 1)           |
| Offset (approx) | NS ≈ AD − 879/880          | BS ≈ AD + 56/57                 |

There is also a **Solar Nepal Sambat** variant (introduced ~2020 in Lalitpur Metropolitan City) with fixed month lengths and Gregorian-style leap years for administrative use. Primary focus of this library should be the traditional **lunar** NS; solar can be an optional mode.

---

## 2. Calendar Structure

### Months (12 standard + intercalary)
| # | Newar / Roman     | Devanagari | Approx. Gregorian | Notes                  |
|---|-------------------|------------|-------------------|------------------------|
| 1 | Kachhalā         | कछला      | Oct–Nov          | Year starts here       |
| 2 | Thinlā           | थिंला     | Nov–Dec          |                        |
| 3 | Pwanhelā / Pohelā| प्वँहेला  | Dec–Jan          |                        |
| 4 | Silā / Sillā     | सिला      | Jan–Feb          |                        |
| 5 | Chilā / Chillā   | चिला      | Feb–Mar          |                        |
| 6 | Chaulā           | चौला      | Mar–Apr          |                        |
| 7 | Bachhalā         | बछला      | Apr–May          |                        |
| 8 | Tachhalā         | तछला      | May–Jun          |                        |
| 9 | Dilā / Dillā     | दिला      | Jun–Jul          |                        |
|10 | Gunlā            | गुंला     | Jul–Aug          |                        |
|11 | Yanlā            | यंला      | Aug–Sep          |                        |
|12 | Kaulā            | कौला      | Sep–Oct          |                        |
|13 | Analā            | अनला      | Intercalary      | Adhik Māsa             |
|—  | Nhanlā           | न्हंला    | Skipped month    | Rare kṣaya māsa        |

Month names are assigned according to the **solar longitude** of the Sun at the new moon that begins the month (roughly corresponding to the sidereal zodiac).

### Fortnights (Pakṣa) and Tithis
- **Thwa** (थ्व) / Shukla Pakṣa: bright fortnight (new moon → full moon), tithis 1–15 (Pāru / Pratipadā → Punhi / Pūrṇimā).
- **Gā** (गा) / Kṛṣṇa Pakṣa: dark fortnight (full moon → new moon), tithis 1–15 (or 16–30 in some numbering; traditionally counted 1–15 again, with 15 = Āmai / Amāvasyā).
- Tithi names: Pāru, Dvitīyā, Tṛtīyā, Caturthī, Pañcamī, Ṣaṣṭhī, Saptamī, Aṣṭamī, Navamī, Daśamī, Ekādaśī, Dvādaśī, Trayodaśī, Caturdaśī, Punhi / Āmai.

### Special Tithi Behaviour
Because a tithi averages ~23 h 37 min (and varies), relative to a solar day:
- **Repeated tithi** (adhika tithi): same number on two consecutive solar days.
- **Skipped tithi** (kṣaya tithi): a number is missing between two consecutive solar days.

These must be flagged in the date representation (common convention in the algorithm paper: indicator 8 = repeated, 9 = skipped).

---

## 3. How Dates Are Computed (Astronomical Method)

**Do not use fixed “every 3 years” rules.** Analā does not occur on a simple 3-year cycle; Nhanlā is irregular. The only accurate approach for arbitrary past/future dates is pure astronomical computation.

### High-Level Algorithm (Gregorian → NS)

1. Convert Gregorian date (and optional time) to **Julian Day (JD)** number.
2. Compute **local sunrise** at the reference location (default: Kathmandu) for that civil day.  
   - Use Meeus formulas for solar transit + hour angle.  
   - Account for equation of time, declination, atmospheric refraction.
3. At that exact sunrise moment, compute:
   - Solar ecliptic longitude λ☉  
   - Lunar ecliptic longitude λ☽  
   - Elongation = (λ☽ − λ☉) mod 360°
4. **Tithi** = ⌈ elongation / 12 ⌉ (1–30 range, then map to pakṣa + 1–15).
5. Compare with previous day’s tithi to detect repeated (8) or skipped (9) tithi.
6. Find the **most recent new moon** before the current sunrise (and the next one).  
   - Use Meeus lunar phase formulas (mean synodic month 29.530588861 d + correction terms for anomalies, evection, etc.).
7. At the new moon that starts the current lunar month, compute solar longitude → **month number** = ⌈ solar_longitude / 30 ⌉.
8. Detect special months:
   - **Analā**: two consecutive new moons fall in the same solar month (same month number).
   - **Nhanlā**: a solar month contains no new moon (month number jumps by 2).
9. **NS Year** (from Ranjitkar, using Kali Yuga epoch for stability):

   ```
   days_since_ky = jd - 588465.5
   ky_year = floor( days_since_ky + (10 - ns_month) * 30 / 365.25636 )
   saka_year = ky_year - 3179
   ns_year = saka_year - 800
   ```

   (The month adjustment accounts for the fact that the year number changes at the Kachhalā new year, not at a fixed solar point.)

10. Assemble the full NS date:
    - Year
    - Month number + type (normal / Analā / Nhanlā)
    - Pakṣa (Thwa / Gā)
    - Tithi number + type (normal / repeated / skipped)
    - Weekday (from JD)

### Reverse Conversion (NS → Gregorian)
Search or invert the above (binary search over JD range, or accumulate lunar months from a known anchor). For practical ranges a binary search over JD is simple and reliable.

### Precision Recommendations
- Prefer Meeus algorithms (or higher-precision modern ephemerides) over the low-precision formulations in the 2021 paper.
- Always evaluate tithi **at local sunrise**, not at midnight or noon.
- Default location: 27.7172° N, 85.3240° E, altitude ~1400 m, with standard refraction.
- Allow optional `latitude` / `longitude` parameters for other cities.
- Validate against:
  - nepalsambat.app
  - Known historical inscriptions / published panchāṅgs
  - Official Nepal Panchanga Nirnayak Samiti data where available
  - Current date (NS 1147 Thinlā Thwa 8 on 2026-12-17)

---

## 4. Recommended Architecture for the Ruby Gem

### Suggested Public API

```ruby
require 'nepal_sambat'

# From Gregorian
date = NepalSambat::Date.from_gregorian(2026, 12, 17)
# or NepalSambat::Date.new(Date.new(2026, 12, 17))

date.year          # 1147
date.month         # 2
date.month_name    # "Thinlā" or "थिंला"
date.paksha        # :thwa or :ga
date.tithi         # 8
date.tithi_name    # "Aṣṭamī"
date.repeated?     # false
date.skipped?      # false
date.analā?        # false
date.nhanlā?       # false
date.weekday       # :thursday
date.to_s          # "NS 1147 Thinlā Thwa Aṣṭamī"
date.to_gregorian  # Date object

# Location override
date = NepalSambat::Date.from_gregorian(2026, 12, 17, latitude: 27.7, longitude: 85.3)

# Formatting
date.format("%Y %m %p %t")  # custom formatters for Roman / Devanagari
```

### Internal Modules
- `NepalSambat::Astronomy` — JD conversion, solar/lunar longitudes, sunrise, new moon finder (port or wrap Meeus formulas).
- `NepalSambat::Calendar` — month naming, Analā/Nhanlā detection, year calculation, tithi type logic.
- `NepalSambat::Date` — value object holding the full date + conversion methods.
- Constants: month names (Roman + Devanagari), tithi names, reference location, epochs.

### Dependencies
Prefer **zero external dependencies** for maximum portability. Implement the necessary astronomical formulas in pure Ruby (or extract a small shared core later).  
If a high-quality pure-Ruby or C-extension astronomy library exists and is well-maintained, it can be considered.

### Testing Strategy
- Fixture table of known dates (Gregorian ↔ NS) covering:
  - Normal months
  - Analā years
  - Nhanlā years (rare — use historical examples from the paper, e.g. around NS 1103)
  - Repeated and skipped tithis
  - Year boundaries (Mha Pūjā dates)
  - Extreme past (e.g. 1000 CE) and future (e.g. 2100 CE)
- Property tests: round-trip conversion within ±1 day tolerance near tithi boundaries (document the expected behaviour).
- Continuous integration against a small set of “golden” dates published by nepalsambat.app or official sources.

---

## 5. Multi-Language Strategy

1. **Implement and thoroughly test the core algorithm in Ruby** (or, if preferred for performance, in a language that can generate bindings: Rust or C).
2. Extract pure algorithmic functions (no language-specific date libraries) so they can be ported mechanically.
3. Publish:
   - Ruby gem (`nepal_sambat`)
   - npm package (TypeScript)
   - Go module
   - Python package
   - etc.
4. Share a common set of test vectors (JSON or CSV of Gregorian ↔ expected NS) so all language implementations stay in sync.
5. Document the reference location and the exact astronomical methods used so downstream users can reproduce results.

---

## 6. Edge Cases & Implementation Notes

- **Tithi boundaries**: Near sunrise the tithi can flip. Always use the value at the computed sunrise instant.
- **Repeated / skipped tithis**: Must be reported; many cultural events are tied to specific tithis.
- **Analā placement**: The extra month receives a special marker (commonly month number + `.3` or a flag). It is still named after the solar month it occupies.
- **Nhanlā**: Rare; the algorithm must detect the missing month number.
- **Timezone**: All sunrise calculations should be in local mean solar time or properly converted to UTC. Kathmandu is UTC+5:45.
- **Historical accuracy**: For dates before the 20th century the modern formulas are still excellent; differences of a few minutes rarely change the civil tithi.
- **Solar Nepal Sambat**: Optional second mode with fixed month lengths (30/31 days + leap day in Chaulā) if needed for administrative use.

---

## 7. Validation Anchors (Examples)

- 2026-12-17 → NS 1147 Thinlā Thwa 8 (confirmed by nepalsambat.app)
- Nepal Sambat 1147 new year (Mha Pūjā) → ~10 November 2026
- Epoch region: around 20–24 October 879 CE = NS 1 Kachhalā Thwa 1
- Known Analā / Nhanlā examples from Ranjitkar’s paper (NS 1102–1103)

---

## 8. Recommended Next Steps for Implementation

1. Port or re-implement the core astronomical primitives (JD, solar longitude, lunar longitude, sunrise, new moon) using Meeus.
2. Implement the NS-specific logic (tithi at sunrise, month naming, Analā/Nhanlā, year formula).
3. Create a rich `NepalSambat::Date` value object with bidirectional conversion.
4. Build an extensive test suite against published calendars and nepalsambat.app.
5. Add formatting helpers (Devanagari, Newar script, Roman transliteration).
6. Document the reference location and astronomical methods clearly.
7. Publish the Ruby gem; then systematically port the pure functions to other languages using the shared test vectors.

This approach guarantees that every date—past, present, or future—is computed from first principles rather than from a static table, and remains accurate for any civil day in the supported range.

---

**Sources consulted**: Ranjitkar 2021 algorithm paper, Wikipedia Nepal Sambat, nepalsambat.app methodology note, existing .NET and JS implementations, Meeus *Astronomical Algorithms*.
