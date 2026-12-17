# Nepal Sambat Ruby gem

Build a zero-dependency Ruby gem that converts any Gregorian civil day to a traditional lunar Nepal Sambat date (and back) from Meeus astronomy, checked against the published anchors in the handoff, Ranjitkar’s case study, and the ItsMilann reference tests.

The workspace started empty aside from [nepal_sambat_library_handoff.md](../../nepal_sambat_library_handoff.md). This pass ships the Ruby gem only. Shared JSON fixtures are the contract for later JS/Go/Python ports. Solar Nepal Sambat stays out of scope.

## Rules that override the printed formulas

The anchors win when the paper and the handoff disagree.

- **Tithi** is `floor(elongation / 12) + 1` (1 at 0°, 2 at 12°). Section G of the paper defines those intervals. The printed ceiling formula is off at the boundaries and at 0°.
- **Month names** use Lahiri sidereal solar longitude at the new moons that bound the lunation, not tropical longitude. Ranjitkar’s Table 6.4 puts 0° on 18 Oct 1982, which is the sidereal Libra ingress (~180° Lahiri), not tropical Aries. Month index matches the reference: `(rashi_at_ending_new_moon - 7) mod 12`, with Kachhalā = 1.
- **Analā** (month type 3): the lunation contains no sankranti (both new moons in the same rashi). Display name is Analā. Confirmed window: 18 Jul–16 Aug 2023 (NS 1143), then Gunlā on 17 Aug; 17 May–15 Jun 2026 (NS 1146), then Tachhalā on 16 Jun.
- **Nhanlā** (month type 4): the lunation contains two sankrantis. 20 Jan 1983 is NS 1103 with skipped month Sillā; 20 Nov 1963 is NS 1084 with skipped month Thinlā.
- **Year** uses the sidereal Vrishchika sankranti (Lahiri 210°) that opens the NS year: `gregorian_year(that_sankranti) - 879`. Equation 6.14 as printed does not reproduce the anchors (for 17 Dec 2026 it yields ~1150, not 1147). This sankranti rule yields 1147 and matches every Mha Pūjā boundary below. README will say so.
- **Repeated / skipped tithi** follows the paper’s example sequence, not the swapped subtraction in the typeset formula. Compare the 1–30 lunar day with the previous civil day: same day → type 8; forward gap of 2 (mod 30) → type 9 on the later day.

Lahiri approximation (degrees): `23.85709233 + (5028.796195 T + 1.1054348 T²) / 3600`, `T` in Julian centuries from J2000.

## Astronomy (pure Ruby, no ephemeris)

[lib/nepal_sambat/astronomy.rb](../../lib/nepal_sambat/astronomy.rb) (split only if the lunar term table makes it unwieldy):

- Julian Day, Gregorian ↔ JD, including the 69s-class TT offset via an Espenak/Meeus ΔT polynomial so dates far from 2000 stay in Terrestrial Time.
- Apparent solar longitude: Meeus ch. 25.
- Lunar longitude: Meeus ch. 47 Table 47.A (60 periodic terms plus the A1/A2 additives and nutation in longitude).
- Sunrise: Meeus/NOAA transit and hour angle at the location, standard refraction (−0.833°) plus geometric dip from elevation. Default location is Kaal Bhairab: 27.7172° N, 85.3240° E, elevation 1400 m, civil offset UTC+5:45. The 1400 m horizon matches the Mha Pūjā and Analā anchors, so it stays the default.
- New moon: secant iteration on Moon longitude − Sun longitude = 0, same theory as the tithi, not the paper’s low-precision phase series.
- Known-value checks, independent of NS: JD 2451545.0 at 2000-01-01 12:00 TT; new moon of 6 Jan 2000 within a few minutes of 18:14 UT; a sample Kathmandu sunrise between 05:00 and 07:30 NPT.

## Public API

```ruby
date = NepalSambat::Date.from_gregorian(2026, 12, 17)
date = NepalSambat::Date.new(Date.new(2026, 12, 17), latitude: 27.7, longitude: 85.3)

date.year            # 1147
date.month           # 2
date.month_type      # 0 normal, 3 Analā, 4 Nhanlā
date.month_name      # "Thinlā" ( "Analā" when intercalary )
date.paksha          # :thwa or :ga
date.tithi           # 8
date.tithi_name      # "Aṣṭamī"
date.tithi_type      # 0, 8 repeated, 9 skipped
date.repeated? / date.skipped? / date.anala? / date.nhanla?
date.weekday         # :thursday
date.to_s            # "NS 1147 Thinlā Thwa Aṣṭamī"
date.to_gregorian    # Date
date.format("%Y %M %p %T")
```

`analā?` and `nhanlā?` alias the ASCII predicates. Devanagari names and digits are available (`month_name_devanagari`, `to_s(script: :devanagari)`). Roman month names follow the handoff (Kachhalā, Thinlā, Pohelā, Sillā, Chillā, Chaulā, Bachhalā, Tachhalā, Dillā, Gunlā, Yanlā, Kaulā). Devanagari follows the forms the reference asserts: कछला, थिंला, पोहेला, सिल्ला, चिल्ला, चौला, बछला, तछला, दिल्ला, गुंला, ञला, कौला. Tithi 15 is Punhi / पुन्हि in Thwa and Āmai / आमै in Gā.

Reverse conversion is `NepalSambat::Date.from_parts(year:, month:, paksha:, tithi:, month_type: 0, tithi_type: 0)`. Estimate Gregorian year as `ns_year + 879`, then search the civil days in that season. A repeated tithi (type 8) returns the second civil day; a skipped tithi raises `NepalSambat::UnknownDate`.

Civil day is the date in the location’s offset (default +5:45). A time of day does not change the result: 00:05 NPT and 23:55 NPT on the same Kathmandu date match.

## Golden dates

[test/fixtures/golden_dates.json](../../test/fixtures/golden_dates.json), asserted by Minitest:

- 2026-12-17 → NS 1147 Thinlā Thwa Aṣṭamī, Thursday
- 2026-12-05 → 1147 Kachhalā Gā 12
- 2024-02-02 → 1144 Pohelā Gā 7
- Mha Pūjā rollovers (previous day is Kaulā Gā Āmai, next is Kachhalā Thwa Pāru): 2023-11-13/14 → 1144; 2024-11-01/02 → 1145; 2025-10-21/22 → 1146; 2026-11-09/10 → 1147
- Analā and Nhanlā windows listed above
- Epoch: proleptic Gregorian 24 October 879 is NS 0 Kachhalā Thwa Pāru (the paper’s year 0). 20 October 879 is still the previous year.
- Round-trip of every golden date, and a sweep of 2026 that finds at least one type-8 and one type-9 tithi and checks each against the previous day
- One date outside the modern range (e.g. 1000-06-15 and 2100-01-01) only checks structural invariants: month 1–12, tithi 1–15, year near `gregorian_year - 879`

## Gem layout

Bundler gem, `required_ruby_version >= 3.2`, no runtime dependencies, Minitest + Rake. `NepalSambat::Date` is a `Data` object. `frozen_string_literal` on every file. Thin CLI `exe/nepal-sambat 2026-12-17` prints `to_s`. README documents the reference location, Meeus chapters, Lahiri ayanamsa, the year-formula correction, and the elevation choice.

```mermaid
flowchart LR
  gregorian[Gregorian civil day] --> sunrise[Sunrise at location]
  sunrise --> elongation[Moon minus Sun elongation]
  elongation --> tithi[Tithi and paksha]
  sunrise --> newMoons[Previous and next new moon]
  newMoons --> sidereal[Lahiri sidereal Sun]
  sidereal --> month[Month Anala Nhanla]
  sidereal --> year[Year from Vrishchika sankranti]
  tithi --> date[NepalSambat Date]
  month --> date
  year --> date
```
