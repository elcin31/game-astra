"""Unit fixtures for the text parser. These are not measurements of hardware."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from android_session import select_layer, timestamps, Windows, metrics, readings


class AndroidCollection(unittest.TestCase):
    def test_select_only_game(self):
        names = ["SurfaceView[other.app]", "Background SurfaceView[org.gameastra.roma]",
                 "SurfaceView[org.gameastra.roma] (BLAST)#30"]
        self.assertEqual(select_layer("\n".join(names)), names[-1])
        self.assertIsNone(select_layer(names[0]))

    def test_metric_unavailable(self):
        self.assertIsNone(metrics([]))
        self.assertTrue(all(v is None for v in readings("","", "").values()))

    def test_sort_and_filter(self):
        rows = "1000\n1 20 1\n2 0 2\n3 9223372036854775807 1\n4 12 3\n2 20 1"
        self.assertEqual(timestamps(rows), [12,20])

    def test_intervals(self):
        windows = Windows()
        self.assertEqual(windows.append("a", [1,1000001,3000001]), [1.,2.])
        self.assertEqual(windows.append("a", [1000001,3000001,5000001]), [2.])
        self.assertEqual(windows.append("a", [3000001,5000001]), [])
        self.assertEqual(windows.append("a", [10000001,12000001]), [2.])
        self.assertEqual(windows.append("b", [12000001,13000001]), [1.])
        self.assertEqual(windows.breaks, 2)

    def test_summary(self):
        values = [10.]*99+[50.]
        result = metrics(values)
        self.assertEqual(result["slowest_1pct_fps"], 20.)
        self.assertEqual(result["over_33_34_ms"], 1)
        self.assertEqual(result["p99_ms"], 10.)
        self.assertAlmostEqual(result["presented_fps"], 100000/1040)

    def test_units(self):
        row = readings("TOTAL PSS: 100   TOTAL RSS: 200", " temperature: 301\n level: 50",
                       "Thermal Status: 2")
        self.assertEqual(row["pss_kib"], 100)
        self.assertEqual(row["rss_kib"], 200)
        self.assertEqual(row["battery_c"], 30.1)
        self.assertEqual(row["thermal_status"], 2)


if __name__ == "__main__":
    unittest.main()
