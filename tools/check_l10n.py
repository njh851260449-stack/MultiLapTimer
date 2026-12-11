import pathlib
import re

root = pathlib.Path(__file__).resolve().parent.parent / "MultiLapTimer" / "Sources"
l10n = (root / "L10n.swift").read_text(encoding="utf-8")
keys = set(re.findall(r'"([a-z0-9_]+)":', l10n))
used = set()
for path in root.glob("*.swift"):
    if path.name == "L10n.swift":
        continue
    text = path.read_text(encoding="utf-8")
    used.update(re.findall(r'L10n\.[tf]\("([a-z0-9_]+)"', text))
print("table", len(keys), "used", len(used))
print("missing", sorted(used - keys))
print("unused", sorted(keys - used))
