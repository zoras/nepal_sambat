import unittest
from datetime import timedelta

from nepal_sambat import (
    UnknownDate,
    from_gregorian,
    lunar_text,
    solar_from_gregorian,
    solar_from_parts,
    solar_leap,
    solar_month_length,
)


class SolarDateTest(unittest.TestCase):
    def test_anchor_days(self):
        new_year = solar_from_gregorian(2026, 10, 20)
        self.assertEqual("NS 1147 Kachhalā 1", new_year.text())
        self.assertEqual(1, new_year.month)
        self.assertEqual(1, new_year.day)
        self.assertEqual("tuesday", new_year.weekday)

        self.assertEqual("NS 1146 Kaulā 31", solar_from_gregorian(2026, 10, 19).text())
        self.assertEqual("NS 1147 Thinlā 1", solar_from_gregorian(2026, 11, 19).text())
        self.assertEqual("NS 1147 Kachhalā 30", solar_from_gregorian(2026, 11, 18).text())

        thinla = solar_from_gregorian(2026, 12, 17)
        self.assertEqual("NS 1147 Thinlā 29", thinla.text())
        self.assertEqual(1147, thinla.year)
        self.assertEqual(2, thinla.month)
        self.assertEqual(29, thinla.day)
        self.assertEqual("thursday", thinla.weekday)
        self.assertEqual("ने.सं. ११४७ थिंला २९", thinla.text("devanagari"))
        self.assertEqual("𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑑒𑑙", thinla.text("ranjana"))
        with self.assertRaises(ValueError):
            thinla.text("newar")

    def test_leap_day_lands_in_chaula(self):
        self.assertTrue(solar_leap(1144))
        self.assertFalse(solar_leap(1147))
        self.assertEqual(30, solar_month_length(1144, 6))
        self.assertEqual(29, solar_month_length(1147, 6))
        self.assertEqual("NS 1144 Chillā 30", solar_from_gregorian(2024, 3, 17).text())
        self.assertEqual("NS 1144 Chaulā 1", solar_from_gregorian(2024, 3, 18).text())
        self.assertEqual("NS 1144 Chaulā 30", solar_from_gregorian(2024, 4, 16).text())
        self.assertEqual("NS 1147 Chillā 30", solar_from_gregorian(2027, 3, 18).text())
        self.assertEqual("NS 1147 Chaulā 1", solar_from_gregorian(2027, 3, 19).text())
        self.assertEqual("NS 1144 Bachhalā 1", solar_from_gregorian(2024, 4, 17).text())
        self.assertEqual("NS 1147 Bachhalā 1", solar_from_gregorian(2027, 4, 17).text())

    def test_round_trip(self):
        for year in (1147, 1144, 0):
            start = solar_from_parts(year, 1, 1).gregorian
            finish = solar_from_parts(year + 1, 1, 1).gregorian
            cursor = start
            count = 0
            while cursor < finish:
                solar = solar_from_gregorian(cursor.year, cursor.month, cursor.day)
                restored = solar_from_parts(solar.year, solar.month, solar.day)
                self.assertEqual(year, solar.year, cursor.isoformat())
                self.assertEqual(cursor, restored.gregorian, cursor.isoformat())
                cursor += timedelta(days=1)
                count += 1
            self.assertEqual(366 if solar_leap(year) else 365, count)

    def test_missing_day_and_bad_month(self):
        with self.assertRaises(UnknownDate):
            solar_from_parts(1147, 6, 30)
        with self.assertRaises(UnknownDate):
            solar_from_parts(1147, 1, 0)
        with self.assertRaises(ValueError):
            solar_from_parts(1147, 13, 1)

    def test_epoch_and_century_leaps(self):
        self.assertEqual("NS 0 Kachhalā 1", solar_from_gregorian(879, 10, 20).text())
        self.assertTrue(solar_leap(1120))
        self.assertFalse(solar_leap(1020))

    def test_lunar_scripts(self):
        date = from_gregorian(2026, 12, 17)
        self.assertEqual("NS 1147 Thinlā Thwa Aṣṭamī", lunar_text(date))
        self.assertEqual("ने.सं. ११४७ थिंला थ्व अष्टमी", lunar_text(date, "devanagari"))
        self.assertEqual("𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑐠𑑂𑐰𑑅 𑐀𑐲𑑂𑐚𑐩𑐷", lunar_text(date, "ranjana"))
        self.assertIn("𑐀𑐣𑐮𑐵", lunar_text(from_gregorian(2026, 5, 17), "ranjana"))
        self.assertIn("𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵-𑐳𑐶𑐮𑐵", lunar_text(from_gregorian(1983, 1, 20), "ranjana"))
        with self.assertRaises(ValueError):
            lunar_text(date, "newar")


if __name__ == "__main__":
    unittest.main()