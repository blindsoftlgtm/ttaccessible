"""TeamTalk Extensions SDK, format 1. Python 3.8+, standard library only."""
import json
from pathlib import Path
import unicodedata


def _label(text, limit=64):
    if (not isinstance(text, str) or not text or text.strip() != text
            or len(text.encode()) > limit or any(unicodedata.category(c)
            in {"Cc", "Cf", "Zl", "Zp"} for c in text)):
        raise ValueError(f"Expected a single line of 1–{limit} UTF-8 bytes")
    return unicodedata.normalize("NFC", text)


class Extension:
    def __init__(self, name):
        self.name = _label(name)
        self._tools = {}

    def _add(self, title, action, **options):
        title = _label(title)
        if title in self._tools or len(self._tools) >= 20:
            raise ValueError("Use up to 20 distinct tool names")
        self._tools[title] = dict(title=title, action=action, **options)

    def open_panel(self, title, panel):
        if panel not in ("accounts", "bans", "properties", "recaps"):
            raise ValueError("Unknown panel")
        self._add(title, panel)

    def intelligence(self, title, prompt):
        self._add(title, "intelligence", prompt=_label(prompt, 1024))

    def build(self, filename):
        path = Path(filename)
        if path.suffix.lower() != ".ttx" or not self._tools:
            raise ValueError("Provide a .ttx filename and at least one tool")
        package = dict(format=1, name=self.name, tools=list(self._tools.values()))
        path.write_text(json.dumps(package, ensure_ascii=False, indent=2) + "\n",
                        encoding="utf-8")
