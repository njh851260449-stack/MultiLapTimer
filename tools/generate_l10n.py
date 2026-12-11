import re
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(r"C:\Users\Think\OneDrive\Documents\deepseek-harness\default-workspace")
ANDROID = ROOT / "MultiLapTimer" / "app" / "res"
OUT = ROOT / "ios" / "MultiLapTimer" / "Sources" / "L10n.swift"

LANGUAGES = [
    ("zh-Hans", ANDROID / "values" / "strings.xml"),
    ("zh-Hant", ANDROID / "values-zh-rTW" / "strings.xml"),
    ("en", ANDROID / "values-en" / "strings.xml"),
]


def transform(value: str) -> str:
    value = re.sub(r"%\d+\$s", "%@", value)
    value = re.sub(r"%\d+\$d", "%d", value)
    # Android uses two-character \n escapes. Keep those as Swift newline escapes,
    # but escape quotes and any literal newlines.
    value = value.replace('"', '\\"')
    value = value.replace("\r", "")
    value = value.replace("\n", "\\n")
    return value


def read_strings(path: Path):
    tree = ET.parse(path)
    result = {}
    for node in tree.getroot().findall("string"):
        name = node.attrib.get("name")
        if not name:
            continue
        result[name] = transform("".join(node.itertext()))
    return result


def main():
    tables = {code: read_strings(path) for code, path in LANGUAGES}
    lines = [
        "import Foundation",
        "",
        "enum L10n {",
        "    static func t(_ key: String, _ language: AppLanguage) -> String {",
        "        table[language]?[key] ?? table[.english]?[key] ?? key",
        "    }",
        "",
        "    static func f(_ key: String, _ language: AppLanguage, _ arguments: CVarArg...) -> String {",
        "        String(format: t(key, language), arguments: arguments)",
        "    }",
        "",
        "    private static let table: [AppLanguage: [String: String]] = [",
    ]
    for code, _ in LANGUAGES:
        language_enum = {
            "zh-Hans": ".simplified",
            "zh-Hant": ".traditional",
            "en": ".english",
        }[code]
        lines.append(f"        {language_enum}: [")
        for key in sorted(tables[code]):
            value = tables[code][key]
            lines.append(f'            "{key}": "{value}",')
        lines.append("        ],")
    lines += [
        "    ]",
        "}",
        "",
    ]
    OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"wrote {OUT} ({len(tables['zh-Hans'])} keys x {len(LANGUAGES)} languages)")


if __name__ == "__main__":
    main()
