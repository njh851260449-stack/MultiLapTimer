import pathlib
import re
import sys

ROOT = pathlib.Path(r"C:\Users\Think\OneDrive\Documents\deepseek-harness\default-workspace\ios\MultiLapTimer\Sources")


def strip_and_check(text: str, name: str):
    stack = []
    i = 0
    line = 1
    while i < len(text):
        c = text[i]
        if c == "\n":
            line += 1
            i += 1
            continue
        if c == "/" and i + 1 < len(text) and text[i + 1] == "/":
            i = text.find("\n", i)
            if i == -1:
                break
            continue
        if c == "/" and i + 1 < len(text) and text[i + 1] == "*":
            depth = 1
            i += 2
            while i < len(text) and depth:
                if text.startswith("/*", i):
                    depth += 1
                    i += 2
                elif text.startswith("*/", i):
                    depth -= 1
                    i += 2
                else:
                    if text[i] == "\n":
                        line += 1
                    i += 1
            continue
        if c == '"':
            # Triple-quoted strings
            if text.startswith('"""', i):
                end = text.find('"""', i + 3)
                if end == -1:
                    raise SystemExit(f"{name}:{line}: unterminated triple string")
                line += text[i:end].count("\n")
                i = end + 3
                continue
            i += 1
            while i < len(text):
                if text[i] == "\\":
                    i += 2
                    continue
                if text[i] == '"':
                    i += 1
                    break
                if text[i] == "\n":
                    line += 1
                i += 1
            continue
        if c in "([{":
            stack.append((c, line))
        elif c in ")]}":
            if not stack:
                raise SystemExit(f"{name}:{line}: unmatched {c}")
            opening, opened_at = stack.pop()
            pairs = {"(": ")", "[": "]", "{": "}"}
            if pairs[opening] != c:
                raise SystemExit(f"{name}:{line}: {c} closes {opening} from line {opened_at}")
        i += 1
    if stack:
        opening, opened_at = stack[-1]
        raise SystemExit(f"{name}:{opened_at}: unclosed {opening}")


files = sorted(ROOT.rglob("*.swift"))
for path in files:
    text = path.read_text(encoding="utf-8")
    strip_and_check(text, path.name)
    if not text.lstrip().startswith("import"):
        print("WARN no import:", path.name)
    for m in re.finditer(r"Color\(hex:\s*\"[^\"]+\"\)(?!\s*[!?])", text):
        line = text[:m.start()].count("\n") + 1
        print(f"WARN optional color not unwrapped: {path.name}:{line}: {m.group(0)}")
    if "String(format:" in text and "import Foundation" not in text and "import UIKit" not in text:
        print("WARN String(format:) without Foundation/UIKit:", path.name)

print(f"checked {len(files)} Swift files")
