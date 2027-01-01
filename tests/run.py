"""Runs tests/test_*.lua against the addon outside the game (Lua 5.1 via lupa)."""
import glob
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, ".deps"))
from lupa.lua51 import LuaRuntime

HELPERS = r"""
NS, TESTS = {}, {}
function test(name, fn) TESTS[#TESTS + 1] = { name, fn } end
function eq(got, want)
  if got ~= want then
    error("expected " .. tostring(want) .. ", got " .. tostring(got), 2)
  end
end
function fails(reason, result, err)
  if result then error("expected a refusal, got " .. tostring(result), 2) end
  if err ~= reason then error("expected reason " .. reason .. ", got " .. tostring(err), 2) end
end
"""


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def addon_files():
    toc = os.path.join(ROOT, "BagTriage", "BagTriage.toc")
    if not os.path.exists(toc):
        return []
    lines = [line.strip() for line in read(toc).splitlines()]
    return [os.path.join(ROOT, "BagTriage", name) for name in lines if name and not name.startswith("#")]


def main():
    passed = failed = 0
    for test_file in sorted(glob.glob(os.path.join(ROOT, "tests", "test_*.lua"))):
        lua = LuaRuntime()
        lua.execute(HELPERS)
        lua.execute(read(os.path.join(ROOT, "tests", "stubs.lua")))
        load = lua.eval(
            "function(source, name) local f = assert(loadstring(source, name)); f('BagTriage', NS) end"
        )
        for path in addon_files():
            # The window needs widget fakes, so only its own test loads it.
            if path.endswith("UI.lua") and not os.path.basename(test_file).startswith(("test_ui", "test_settings")):
                continue
            if os.path.exists(path):
                load(read(path), "@" + os.path.basename(path))
        lua.execute(read(test_file))
        run = lua.eval("function(i) return pcall(TESTS[i][2]) end")
        for i in range(1, lua.eval("#TESTS") + 1):
            lua.execute("Reset()")
            result = run(i)
            ok = result[0] if isinstance(result, tuple) else result
            if ok:
                passed += 1
            else:
                failed += 1
                print(f"FAIL {os.path.basename(test_file)}: {lua.eval(f'TESTS[{i}][1]')}: {result[1]}")
    print(f"{passed} passed, {failed} failed")
    return 1 if failed or not passed else 0


if __name__ == "__main__":
    sys.exit(main())
