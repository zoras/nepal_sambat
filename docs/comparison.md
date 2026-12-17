# Comparison with nepalsambat.app

On 17 December 2026 the date function shipped in the nepalsambat.app client was run for every civil day from 1 January 1960 through 31 December 2034, for 1 October 879 through 31 December 879, and for the year 1000. That is 27,851 days.

The app is a different implementation. It uses a short sun and moon series, sunrise at geometric altitude −0.833° with no elevation, and equation 6.14 with 802 subtracted where the paper subtracts 800. This library uses Meeus, the 1400 m Kathmandu horizon, and the Vrishchika sankranti year described in [formulas.md](formulas.md). A skipped tithi here is `(today − yesterday) mod 30 == 2`, so a skip from lunar day 30 to lunar day 2 is flagged. The app tests `today − yesterday == 2` and does not wrap.

26,857 days agree on year, month, month type, paksha, lunar day, and tithi type. Every locked anchor in `test/fixtures/golden_dates.json` agrees, except 17 May 2026: both sides call it Analā, and the app leaves `tithi_type` at 0 where this library records the skipped tithi as 9.

The only year disagreement is 18 October through 16 November 1963. Both sides call those days Analā, month 1, type 3. This library keeps NS 1083 until Kachhalā Thwa Pāru on 17 November, which is NS 1084. The app’s month-adjusted formula already prints 1084 on 18 October. That Analā precedes Mha Pūjā, so the year stays 1083.

24 days differ in month or month type. They are sunrises on which a new moon or a sankranti falls, including 17 October 1982 and 13 February 1983 from Table 6.4 of the paper. On the days whose year and month number agree, the lunar day matches on 27,331 days and is one tithi away on 461 days. Those one-tithi days are the short series and the flatter horizon.

The library was not changed to follow the app’s series. Shifting the year marker from Lahiri 210° to Lahiri 180° was tried, because the paper marks “NS 1102 ends, and NS 1103 starts” at its 0° on 18 October 1982, and that 0° is sidereal Libra. The shift assigns NS 1144 to 13 November 2023, the Kaulā day before Mha Pūjā, so the marker remains Vrishchika.
