"""Checks that the safety scan passes the addon and catches what it should."""
import os
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import check_safety


def problems(files):
    with tempfile.TemporaryDirectory() as folder:
        for name, text in files.items():
            with open(os.path.join(folder, name), "w", encoding="utf-8") as handle:
                handle.write(text)
        return check_safety.scan(folder)


TOC = "## Interface: 16001\nCore.lua\nA.lua\n"
ONE = "DeleteCursorItem()\n"


class SafetyScan(unittest.TestCase):
    def test_the_addon_is_clean(self):
        self.assertEqual(check_safety.scan(os.path.join(ROOT, "BagTriage")), [])

    def test_allows_one_delete_in_core(self):
        self.assertEqual(problems({"A.toc": TOC, "Core.lua": ONE, "A.lua": ""}), [])

    def test_catches_a_second_delete(self):
        self.assertTrue(problems({"A.toc": TOC, "Core.lua": ONE + ONE, "A.lua": ""}))

    def test_catches_a_delete_outside_core(self):
        self.assertTrue(problems({"A.toc": TOC, "Core.lua": "", "A.lua": ONE}))

    def test_catches_risky_calls(self):
        for line in ("RunScript(text)", "SendChatMessage('hi')", "AcceptTrade()", "_G['a'..b]()"):
            self.assertTrue(problems({"A.toc": TOC, "Core.lua": "", "A.lua": line + "\n"}), line)


if __name__ == "__main__":
    unittest.main()
