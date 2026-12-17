import json
import unittest
from pathlib import Path

from nepal_sambat import from_gregorian


class GoldenDatesTest(unittest.TestCase):
    def test_fixture(self):
        path = Path(__file__).resolve().parents[1] / "test" / "fixtures" / "golden_dates.json"
        rows = json.loads(path.read_text())
        fields = {
            "year": "year",
            "month": "month",
            "month_name": "month_name",
            "month_type": "month_type",
            "paksha": "paksha",
            "tithi": "tithi",
            "tithi_name": "tithi_name",
            "tithi_type": "tithi_type",
            "weekday": "weekday",
            "skipped_month_name": "skipped_month_name",
            "anala": "anala",
            "nhanla": "nhanla",
        }
        for row in rows:
            year, month, day = (int(part) for part in row["gregorian"].split("-"))
            date = from_gregorian(year, month, day)
            for key, attr in fields.items():
                if key in row:
                    self.assertEqual(row[key], getattr(date, attr), row["gregorian"])


if __name__ == "__main__":
    unittest.main()
