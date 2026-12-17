# Solar Nepal Sambat

Solar Nepal Sambat is the fixed civil calendar Lalitpur adopted from NS 1141 (2020) so offices could print Nepal Sambat without moon phases. `NepalSambat::SolarDate` applies those rules to any proleptic Gregorian day. The lunar calendar remains `NepalSambat::Date`.

## How the two calendars differ

The lunar date is the tithi at Kathmandu sunrise. A month runs from one new moon to the next. Analā adds a month and Nhanlā skips one. The year begins on Mha Pūjā, Kachhalā Thwa Pāru. The Sun only names that lunar month and places the year at the Vrishchika sankranti.

The solar date counts civil days. Each month has a fixed length, the year always starts on 20 October, and a leap day is added to Chaulā. There is no paksha, tithi, Analā, Nhanlā, sunrise, or place.

| | Lunar `Date` | Solar `SolarDate` |
| --- | --- | --- |
| Day | Tithi 1–15 in Thwa or Gā | Civil day 1–30 or 1–31 |
| Month length | About 29 or 30 tithis, varying | Kachhalā through Chilā 30; Chaulā 29, or 30 in a leap year; Bachhalā through Kaulā 31 |
| Year length | About 354 days, or about 384 with Analā | 365 days, 366 in a leap year |
| Year starts | Mha Pūjā | 20 October |

On these days the year and the month name still part company:

| Gregorian | Lunar | Solar |
| --- | --- | --- |
| 20 Oct 2026 | NS 1146 Kaulā Thwa Navamī | NS 1147 Kachhalā 1 |
| 19 Nov 2026 | NS 1147 Kachhalā Thwa Navamī | NS 1147 Thinlā 1 |
| 17 Dec 2026 | NS 1147 Thinlā Thwa Aṣṭamī | NS 1147 Thinlā 29 |

## Rules

Year N begins on 20 October of Gregorian year N + 879 and ends on 19 October of Gregorian year N + 880. Year 1147 runs from 20 October 2026 through 19 October 2027. Year 0 runs from 20 October 879.

| Month | Days | Common year, NS 1147 | Leap year, NS 1144 |
| --- | --- | --- | --- |
| 1 Kachhalā | 30 | 20 Oct – 18 Nov 2026 | 20 Oct – 18 Nov 2023 |
| 2 Thinlā | 30 | 19 Nov – 18 Dec 2026 | 19 Nov – 18 Dec 2023 |
| 3 Pohelā | 30 | 19 Dec 2026 – 17 Jan 2027 | 19 Dec 2023 – 17 Jan 2024 |
| 4 Sillā | 30 | 18 Jan – 16 Feb 2027 | 18 Jan – 16 Feb 2024 |
| 5 Chillā | 30 | 17 Feb – 18 Mar 2027 | 17 Feb – 17 Mar 2024 |
| 6 Chaulā | 29, or 30 | 19 Mar – 16 Apr 2027 | 18 Mar – 16 Apr 2024 |
| 7 Bachhalā | 31 | 17 Apr – 17 May | 17 Apr – 17 May |
| 8 Tachhalā | 31 | 18 May – 17 Jun | 18 May – 17 Jun |
| 9 Dillā | 31 | 18 Jun – 18 Jul | 18 Jun – 18 Jul |
| 10 Gunlā | 31 | 19 Jul – 18 Aug | 19 Jul – 18 Aug |
| 11 Yanlā | 31 | 19 Aug – 18 Sep | 19 Aug – 18 Sep |
| 12 Kaulā | 31 | 19 Sep – 19 Oct | 19 Sep – 19 Oct |

Chaulā of year N falls in Gregorian year N + 880, and so does that year's February. The leap test is the Gregorian rule on N + 880: divisible by 4, and by 400 when divisible by 100. Chaulā then has 30 days. NS 1144 is a leap year because 1144 + 880 = 2024. NS 1147 is a common year because 2027 is not.

29 February and Chaulā's extra day fall in the same Gregorian year, so they cancel for every month after Chaulā. Bachhalā still begins on 17 April. Chillā is the month that contains 29 February, so in a leap year it ends on 17 March instead of 18 March, and Chaulā begins a day earlier.

Month names are the same Roman, Devanagari, and Newa names as the lunar calendar. The solar scheme is applied before NS 1141 with the same proleptic Gregorian leap rule Ruby uses for `Date`.
