"""Inline localized HTML so Sparkle never downloads GitHub's text/plain HTML."""
import argparse
from pathlib import Path
from xml.dom import minidom

SPARKLE = "http://www.andymatuschak.org/xml-namespaces/sparkle"


def embed(feed, version, sources):
    raw = feed.read_text()
    if "sparkle:edSignature" in raw.split("<rss", 1)[0] or "edSignature=" in raw.split("<channel>", 1)[0]:
        raise ValueError("Embed notes before signing the feed")
    doc = minidom.parseString(raw)
    matches = [item for item in doc.getElementsByTagName("item")
               if any(node.firstChild.data == version for node in
                      item.getElementsByTagNameNS(SPARKLE, "version"))]
    if len(matches) != 1:
        raise ValueError(f"Expected one item for build {version}")
    item = matches[0]
    enclosure, = item.getElementsByTagName("enclosure")
    for node in list(item.childNodes):
        if node.nodeName == "description" or node.nodeName == "sparkle:releaseNotesLink":
            if node.previousSibling and node.previousSibling.nodeType == node.TEXT_NODE and not node.previousSibling.data.strip():
                item.removeChild(node.previousSibling)
            item.removeChild(node)
    for lang, path in sources:
        html = path.read_text().strip()
        if not html or "]]>" in html:
            raise ValueError(f"Invalid HTML in {path}")
        if "<html" not in html.lower():
            html = (f'<!DOCTYPE html><html lang="{lang}"><head><meta charset="utf-8">'
                    '<style>body{font: -apple-system-body; color-scheme:light dark; line-height:1.45}'
                    'li{margin-bottom:0.6em}</style></head><body><main>' + html + '</main></body></html>')
        node = doc.createElement("description")
        node.setAttribute("xml:lang", lang)
        node.setAttributeNS(SPARKLE, "sparkle:format", "html")
        node.appendChild(doc.createCDATASection(html))
        item.insertBefore(node, enclosure)
        item.insertBefore(doc.createTextNode("\n            "), enclosure)
    result = raw[:raw.index("<rss")] + doc.documentElement.toxml() + "\n"
    minidom.parseString(result)
    feed.write_text(result)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("feed", type=Path)
    parser.add_argument("build")
    parser.add_argument("english", type=Path)
    parser.add_argument("french", type=Path, nargs="?")
    args = parser.parse_args()
    files = [("en", args.english)]
    if args.french:
        files.append(("fr", args.french))
    embed(args.feed, args.build, files)
