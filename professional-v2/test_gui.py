import json
import sys
import tempfile
import unittest
from pathlib import Path
from app import main

@unittest.skipUnless(sys.platform == "win32", "Windows GUI smoke test")
class GuiSmokeTests(unittest.TestCase):
    def test_startup_preferences(self):
        for language in ("fa", "en"):
            for theme in ("light", "dark"):
                with self.subTest(language=language, theme=theme):
                    with tempfile.TemporaryDirectory() as directory:
                        folder = Path(directory)
                        (folder / "settings.json").write_text(
                            json.dumps({"language": language, "theme": theme}),
                            encoding="utf-8")
                        main(smoke=True, data_dir=folder)
                        self.assertTrue((folder / "data.sqlite").is_file())
