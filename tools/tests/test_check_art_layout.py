"""Image layout tests using synthetic artwork only."""
import sys
import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from check_art_layout import inspect


class ArtLayoutTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.path = Path(self.dir.name) / "fixture.png"

    def sheet(self, *, drift=False, blank=False, edge=False):
        im = Image.new("RGBA", (80, 40))
        draw = ImageDraw.Draw(im)
        for i in range(8):
            if blank and i == 2:
                continue
            x, y = (i % 4) * 20, (i // 4) * 20
            draw.rectangle((x if edge and i == 2 else x + 6, y + 4,
                            x + 12, y + (11 if drift and i == 2 else 17)), fill="white")
        im.save(self.path)
        return inspect(self.path, "sheet", 20, 20)[1]

    def test_aligned_grid_passes(self):
        self.assertEqual(self.sheet(), [])

    def test_drift_is_reported(self):
        self.assertIn("baseline varies by 6 px", " ".join(self.sheet(drift=True)))

    def test_missing_cell_is_reported(self):
        self.assertIn("row 1, column 3: no visible figure", self.sheet(blank=True))

    def test_cell_edge_is_reported(self):
        self.assertIn("row 1, column 3: figure touches a cell edge", self.sheet(edge=True))

    def test_wrong_dimensions_report_grid(self):
        Image.new("RGBA", (79, 40)).save(self.path)
        self.assertIn("expected 80x40", " ".join(inspect(self.path, "sheet", 20, 20)[1]))

    def test_opaque_rgb_sheet_is_rejected(self):
        Image.new("RGB", (80, 40)).save(self.path)
        self.assertIn("walking sheet has no alpha transparency",
                      inspect(self.path, "sheet", 20, 20)[1])

    def test_scene_accepts_larger_exact_ratio_and_rejects_wrong_ratio(self):
        Image.new("RGB", (1536, 960)).save(self.path)
        self.assertEqual(inspect(self.path, "scene")[1], [])
        Image.new("RGB", (1536, 1024)).save(self.path)
        self.assertIn("scene must have an exact 16:10 aspect ratio",
                      inspect(self.path, "scene")[1])

    def test_scene_rejects_undersized_image(self):
        Image.new("RGB", (640, 400)).save(self.path)
        self.assertIn("scene must be at least 1280x800", inspect(self.path, "scene")[1])


if __name__ == "__main__":
    unittest.main()
