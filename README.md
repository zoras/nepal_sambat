# nepal_sambat

Astronomical Nepal Sambat (नेपाल संवत्) for any proleptic Gregorian civil day. The traditional lunar calendar is computed from Jean Meeus’s solar and lunar theory. There is no lookup table and no runtime dependency.

Source and homepage: <https://github.com/zoras/nepal_sambat>. Published at <https://rubygems.org/gems/nepal_sambat>.

```ruby
require "nepal_sambat"

date = NepalSambat::Date.from_gregorian(2026, 12, 17)
date.to_s       # => "NS 1147 Thinlā Thwa Aṣṭamī"
date.year       # => 1147
date.month      # => 2
date.paksha     # => :thwa
date.tithi      # => 8
date.tithi_name # => "Aṣṭamī"
date.weekday    # => :thursday

date.to_s(script: :devanagari) # => "ने.सं. ११४७ थिंला थ्व अष्टमी"
date.to_s(script: :ranjana)    # => "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑐠𑑂𑐰𑑅 𑐀𑐲𑑂𑐚𑐩𑐷"
```

`NepalSambat::Date.new(Date.new(2026, 12, 17))` does the same conversion. A clock time does not change the result: the tithi is the one in force at local sunrise on that civil day.

```bash
nepal-sambat 2026-12-17
# NS 1147 Thinlā Thwa Aṣṭamī

nepal-sambat --solar 2026-12-17
# NS 1147 Thinlā 29
```

## What is evaluated

The reference place is Kaal Bhairab at Hanuman Dhoka, Kathmandu: 27.7172° N, 85.3240° E, elevation 1400 m, civil offset UTC+5:45. Sunrise uses the Meeus/NOAA transit and hour angle. The geometric horizon includes standard refraction (0.833°) and dip for 1400 m. That horizon lands on the published Mha Pūjā and Analā boundaries, so it is the default.

Pass another place when you need it. A longitude without `utc_offset` uses local mean time (`longitude / 15`).

```ruby
NepalSambat::Date.from_gregorian(2026, 12, 17, latitude: 27.7, longitude: 85.3)
```

At sunrise the library computes apparent lunar and solar ecliptic longitudes (Meeus chapters 47 and 25, with nutation). The tithi is `floor(elongation / 12) + 1`, which is 1 on the interval [0°, 12°). Comparing that 1–30 lunar day with the previous civil day sets `tithi_type`:

| `tithi_type` | meaning |
| --- | --- |
| 0 | the next tithi |
| 8 | the same tithi as yesterday (`repeated?`) |
| 9 | one tithi was skipped (`skipped?`) |

Month names come from the Lahiri sidereal longitude of the Sun at the new moons that bound the lunation. The month index is `(rashi_at_ending_new_moon - 7) mod 12`, with Kachhalā = 1.

| `month_type` | meaning |
| --- | --- |
| 0 | ordinary month |
| 3 | Analā, a lunation with no sankranti (`anala?`) |
| 4 | Nhanlā, a lunation with two sankrantis (`nhanla?`) |

`analā?` and `nhanlā?` are the same predicates. During Analā, `month_name` is `"Analā"`. During Nhanlā it joins the two solar months, and `skipped_month_name` names the one that has no new moon of its own.

The year is the Gregorian year of the sidereal Vrishchika sankranti (Lahiri 210°) that opened the year, minus 879. For 17 December 2026 that is 1147. Equation 6.14, the printed Kali Yuga formula, evaluates to 1149 on that date. The tithi ceiling, that year formula, and the reading of 24 October 879 are set out in [docs/formulas.md](docs/formulas.md). A day-by-day check against nepalsambat.app is in [docs/comparison.md](docs/comparison.md).

New moons are the roots of Moon longitude − Sun longitude, iterated with the same theory as the tithi. ΔT (TT − UT) uses the Espenak & Meeus polynomials, so dates far from J2000 stay in Terrestrial Time.

Input dates are proleptic Gregorian, including dates before the 1582 reform. Under that convention, 24 October 879 is NS 0 Kachhalā Thwa Pāru, which is the epoch in the paper.

## Reverse conversion

```ruby
NepalSambat::Date.from_parts(year: 1147, month: 2, paksha: :thwa, tithi: 8)
```

`month_type` defaults to 0 and `tithi_type` defaults to 0. Type 8 returns the second civil day of a repeated tithi. A tithi that never occurs at sunrise raises `NepalSambat::UnknownDate`. On 16 June 2026 the Tachhalā lunation begins at Dvitīyā, so Thwa Pāru of that month is one of those missing tithis.

## Format

`format` replaces these tokens: `%Y` year, `%m` month number, `%M` month name, `%N` Devanagari month, `%R` Newa month, `%p` paksha, `%P` Devanagari paksha, `%r` Newa paksha, `%t` tithi number, `%T` tithi name, `%D` Devanagari tithi, `%S` Newa tithi, `%w` weekday, `%%` a percent sign.

`script: :ranjana` returns Unicode Newa (Prachalit), the encoded Newar script. Month names and the paksha names Thwa and Gā follow the Nepal Sambat spellings, so Thwa and Gā keep the visarga. A Newa font, such as Noto Sans Newa, draws these characters. [Ranjana Lipi Regular](https://nepalifonts.net/fonts/ranjana-lipi-regular) is a separate display font: its Ranjana glyphs are assigned to Latin keys.

## Anchors

These are checked in `test/fixtures/golden_dates.json`.

- 17 Dec 2026 → NS 1147 Thinlā Thwa Aṣṭamī
- 5 Dec 2026 → NS 1147 Kachhalā Gā Dvādaśī
- 2 Feb 2024 → NS 1144 Pohelā Gā Saptamī
- Mha Pūjā (Kachhalā Thwa Pāru), the day after Kaulā Gā Āmai: 14 Nov 2023 (1144), 2 Nov 2024 (1145), 22 Oct 2025 (1146), 10 Nov 2026 (1147)
- Analā: 18 Jul–16 Aug 2023 (NS 1143), then Gunlā; 17 May–15 Jun 2026 (NS 1146), then Tachhalā
- Nhanlā: 20 Jan 1983 (NS 1103, Sillā skipped), 20 Nov 1963 (NS 1084, Thinlā skipped)

## Solar Nepal Sambat

`NepalSambat::SolarDate` is the fixed administrative calendar. The year starts on 20 October, Chaulā has 29 days, and it has 30 when Gregorian year `NS year + 880` is a leap year. The other lengths are 30 for Kachhalā through Chilā and 31 for Bachhalā through Kaulā. The rules, and where they part from the lunar date, are in [docs/solar.md](docs/solar.md).

```ruby
solar = NepalSambat::SolarDate.from_gregorian(2026, 12, 17)
solar.to_s  # => "NS 1147 Thinlā 29"
solar.day   # => 29
```

## Development

The TypeScript, Go, and Python ports live in `typescript/`, `go/`, and `python/`. Each converts a Gregorian civil day to the lunar date at Kathmandu and to the solar date, and renders Roman, Devanagari, and Newa names. The lunar conversion checks `test/fixtures/golden_dates.json`. The ports stay in this repository so a change to the calendar moves with every port. A separate repository can wait until a port has its own release cycle.

```bash
bundle install
bundle exec rake test
npm test --prefix typescript
go test -C go
python3 -m unittest discover -s python
```

## Releasing

Bundler's gem tasks publish the version already written in `lib/nepal_sambat/version.rb`. `rake version:bump` writes the next SemVer number into that file and into `Gemfile.lock`: `patch` increments the last number, `minor` increments the middle number and resets the patch to 0, and `major` increments the first number and resets the rest to 0. With no argument, the level is `patch`.

```bash
bundle exec rake version:bump          # 0.1.1 -> 0.1.2
bundle exec rake 'version:bump[minor]' # 0.1.1 -> 0.2.0
bundle exec rake 'version:bump[major]' # 0.1.1 -> 1.0.0
bundle exec rake build                 # pkg/nepal_sambat-<version>.gem
bundle exec rake install               # build and install into the local Ruby
bundle exec rake release               # tag v<version>, push the branch and tag, push the gem
```

Quote the task in zsh so the brackets are not a glob. Commit the version change before releasing.

`rake release` refuses a dirty tree. It needs a git remote and a RubyGems login (`gem signin`). The gemspec requires multi-factor authentication on the account that pushes. It tags `v` plus the current version. When that tag already exists, the task skips the tag and the git push, and still tries to push the gem. RubyGems will not replace a version that was already pushed, so each release needs a new version.

Ruby 3.2 or newer. Names are returned in Roman transliteration, Devanagari, and Newa.
