# Tithi, year, and epoch

Two formulas in Saunak Ranjitkar’s paper, repeated in `nepal_sambat_library_handoff.md`, do not produce the Nepal Sambat day and year this library returns. Equation 6.6 is the tithi. Equation 6.14 is the year. The dates below are what the library follows instead. Sunrise, the Lahiri month, and Analā / Nhanlā are described in the README.

## Tithi

A tithi is one 12° step of the Moon ahead of the Sun. That gap is the elongation, 0° at new moon and approaching 360° at the next new moon.

Section F of the paper states the intervals in words: 0°–12° is day one, 12+°–24° is day two, 24+°–36° is day three. Day one is Pāru.

Equation 6.6 then writes a ceiling:

```text
tithi(jd) = ceil(lunar-angle-at-sunrise / 12)
```

The sentence above that equation says dividing the angle by 12 gives an integer from 0 to 29, and that ceiling the integer gives the tithi. An integer in 0..29 is unchanged by a ceiling, so that reading never reaches day 1 as section F describes it. Applied to the real quotient, the ceiling has two bad instants:

| elongation | `ceil(elongation / 12)` | tithi in force |
| --- | --- | --- |
| 0° | 0 | 1 (Pāru) |
| 12° | 1 | 2, once the first 12° step has been completed |
| 11.9° | 1 | 1 |

There is no tithi 0. At an exact multiple of 12° the ceiling is still the tithi that ends at that instant.

The library uses the half-open intervals, which number every elongation in [0°, 360°) as a tithi from 1 to 30:

```text
tithi = floor(elongation / 12) + 1
```

| elongation | tithi |
| --- | --- |
| [0°, 12°) | 1 |
| [12°, 24°) | 2 |
| [348°, 360°) | 30 (Gā Āmai) |

`Calendar.lunar_day_number` implements that. A sunrise almost never falls on an exact multiple of 12°, so the ceiling and the floor agree on an ordinary civil day. They disagree at new moon and at every exact 12° boundary. The floor form is the one that labels those instants as tithis 1 through 30.

The 1–30 lunar day is then split into a paksha and a tithi of 1–15. Lunar days 1–15 are Thwa. Lunar days 16–30 are Gā, and the displayed tithi is `lunar_day - 15`, so lunar day 30 is Gā Āmai.

## Year

A Nepal Sambat year changes at Mha Pūjā, the sunrise of Kachhalā Thwa Pāru, in late October or November. It does not change on 1 January.

Meeus gives the Sun’s tropical longitude, measured from the moving equinox. Lahiri ayanamsa shifts that into the sidereal zodiac used for the rashi names. Vrishchika (sidereal Scorpio) starts at 210° of that longitude. `Calendar.ns_year` walks back from the new moon that ends the current lunation to the most recent instant the Sun was at 210°, using mean sidereal motion (`365.25636` days for 360°). The Nepal Sambat year is the Gregorian year of that instant minus 879.

On 17 December 2026 the sankranti has already occurred in November 2026, so the year is 2026 − 879 = 1147. The boundary checked in the fixtures is the civil day: 9 November 2026 is still 1146, and 10 November 2026 is Kachhalā Thwa Pāru of 1147.

The walk uses mean solar motion. The Sun’s true speed varies by a few percent, so the reconstructed instant can miss the true sankranti by days. Vrishchika falls in November, and a miss of days stays inside that Gregorian year.

### Equation 6.14

Section K also offers a year counted from the Kali Yuga epoch, JD 588465.5. Equation 6.14 is:

```text
days_since_ky = jd - 588465.5
ky_year = floor( (days_since_ky + (10 - ns_month) × 30) / 365.25636 )
ns_year = ky_year - 3179 - 800
```

The handoff drops the parentheses around the sum, so the division applies only to `(10 - ns_month) × 30`. For 17 December 2026 at 0h UT the Julian Day is 2461391.5, Thinlā is month 2, and `days_since_ky` is 1,872,926. The handoff expression then evaluates to 1,868,947, which is not a year.

With the parentheses as printed in equation 6.14, the same inputs are:

```text
(1,872,926 + (10 - 2) × 30) / 365.25636 = 5128.359…
floor = 5128
5128 - 3179 - 800 = 1149
```

1149 is two years above the year in force, 1147. The library does not use equation 6.14. The sankranti rule is what matches the Mha Pūjā dates in `test/fixtures/golden_dates.json`.

nepalsambat.app prints 1147 for that December day by subtracting 802 instead of 800. The day-by-day comparison is in [comparison.md](comparison.md). The year marker stays at 210°. Moving it to the paper’s 0°, which is Lahiri 180°, makes 13 November 2023 — the day before Mha Pūjā — NS 1144.

## Epoch

Section K dates the era to 24 October 879 and calls that day NS year 0.

Input dates are proleptic Gregorian, including years before the 1582 reform. Ruby’s `Date` and the Meeus Julian Day formula (chapter 7) apply the Gregorian leap-year rules backward. In October 879 the Julian calendar, which was the civil calendar then, labels a given sunrise four days earlier than the proleptic Gregorian date. The library reads the numbers 24 October 879 as a proleptic Gregorian date.

On that date the rules above return NS 0 Kachhalā Thwa Pāru: year 0, the first month, the bright fortnight, lunar day 1. Nearby days:

| proleptic Gregorian | Nepal Sambat |
| --- | --- |
| 20 October 879 | NS −1 Kaulā Gā Dvādaśī |
| 24 October 879 | NS 0 Kachhalā Thwa Pāru |
| 28 October 879 | NS 0 Kachhalā Thwa Ṣaṣṭhī |

28 October 879 is the proleptic Gregorian date of Julian 24 October 879. By then Pāru has passed. Year 0 is also the value that makes the modern year line up: 2026 − 1147 = 879. If 24 October 879 were year 1, December 2026 would be 1148.
