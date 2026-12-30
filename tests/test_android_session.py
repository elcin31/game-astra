"""Unit fixtures for the text parser. These are not measurements of hardware."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from android_session import select_layer, timestamps, Windows, metrics, readings, presentation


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
        self.assertEqual(windows.append("a", [1,1000001,3000001]), [])
        self.assertEqual(windows.append("a", [1000001,3000001,5000001]), [2.])
        self.assertEqual(windows.append("a", [3000001,5000001]), [])
        self.assertEqual(windows.append("a", [10000001,12000001]), [2.])
        self.assertEqual(windows.append("b", [12000001,13000001]), [])
        self.assertEqual(windows.breaks, 2)

    def test_stale_and_missing_windows(self):
        state = Windows()
        self.assertEqual(state.append("a", [1, 2000001]), [])
        self.assertEqual(state.append("a", [1, 1000001]), [])
        self.assertEqual(state.append("a", [2000001, 3000001]), [1.])
        self.assertEqual(state.append("a", [1, 4000001, 6000001]), [2.])
        self.assertEqual(state.append("a", []), [])
        self.assertEqual(state.append("a", [1, 4000001, 6000001]), [])
        self.assertEqual(state.append("a", [6000001, 7000001]), [1.])
        self.assertEqual(state.breaks, 2)

    def test_minute_buckets_and_missing_intervals(self):
        def sample(t, breaks, frames):
            return dict(elapsed_s=t, window_breaks=breaks, intervals_ms=frames)
        result = presentation([sample(0, 0, []), sample(61, 0, [33.34, 41]),
                               sample(62, 0, []), sample(63, 0, [50, 45]),
                               sample(64, 1, [55, 60]), sample(120, 1, [16, 44])])
        self.assertEqual(result["observed_only"]["intervals"], 8)
        self.assertEqual(result["longest_run_over_33_34_ms"], 3)
        self.assertEqual(result["minutes"][1]["observed_only"]["over_33_34_ms"], 5)
        self.assertIsNone(result["minutes"][0]["observed_only"])
        self.assertEqual(result["minutes"][2]["start_s"], 120)
        self.assertIsNone(presentation([])["longest_run_over_33_34_ms"])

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
