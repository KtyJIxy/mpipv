"""Small helpers for the emulator run: find things on screen from a UI dump."""
import re
import subprocess
import sys
import xml.etree.ElementTree as ET


def adb(*args):
    return subprocess.run(["adb", *args], capture_output=True, text=True).stdout


def center(bounds):
    a, b, c, d = map(int, re.findall(r"\d+", bounds))
    return (a + c) // 2, (b + d) // 2


def find(needle):
    """Centre of the first element whose text, description or resource id contains `needle`."""
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    xml = adb("shell", "cat", "/sdcard/ui.xml")
    try:
        root = ET.fromstring(xml[xml.index("<"):])
    except Exception:
        return None
    for node in root.iter("node"):
        hay = " ".join(node.get(k, "") for k in ("content-desc", "text", "resource-id"))
        if needle.lower() in hay.lower():
            return center(node.get("bounds"))
    return None


if __name__ == "__main__":
    pos = find(sys.argv[1])
    if not pos:
        sys.exit(1)
    print(*pos)
