#!/usr/bin/env python3
"""Parse the MedlinePlus health topic XML into a local English store.

Run:  python3 tool/medlineplus.py

Reads  data/medlineplus/topics_raw.xml   (the official daily XML file)
Writes data/medlineplus/topics_en.json   (every English topic, sections split)

The raw XML is kept so a re-run never re-downloads, and so a bad Arabic
translation can be fixed without touching the English source.

Only the topic summary is stored. On MedlinePlus the summaries are public
domain; the rest of a topic page (linked articles, images, and anything
licensed from another publisher) is not, and is not copied here. Attribution
"Source: MedlinePlus, National Library of Medicine" is shown in the app.
"""

import html
import json
import re
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "medlineplus" / "topics_raw.xml"
OUT = ROOT / "data" / "medlineplus" / "topics_en.json"


class Sections(HTMLParser):
    """Collects headings, paragraphs and list items from a summary blob."""

    def __init__(self):
        super().__init__()
        self.sections = []
        self.heading = None
        self.buf = []
        self.mode = None
        self.items = []

    def _flush_text(self):
        text = re.sub(r"\s+", " ", "".join(self.buf)).strip()
        self.buf = []
        if not text:
            return
        if self.mode == "li":
            self.items.append(text)
        else:
            if self.heading is None:
                self.sections.append({"heading": "", "paras": [text], "bullets": []})
            else:
                self.sections[-1]["paras"].append(text)

    def _flush_items(self):
        if self.items:
            if self.heading is None:
                self.sections.append({"heading": "", "paras": [], "bullets": self.items})
            else:
                self.sections[-1]["bullets"].extend(self.items)
        self.items = []

    def handle_starttag(self, tag, attrs):
        if tag == "h3":
            self._flush_text()
            self._flush_items()
            self.heading = ""
            self.mode = "h3"
        elif tag == "p":
            self._flush_text()
            self.mode = "p"
        elif tag == "li":
            self._flush_text()
            self.mode = "li"
        elif tag == "br":
            self.buf.append(" ")

    def handle_endtag(self, tag):
        if tag == "h3":
            text = re.sub(r"\s+", " ", "".join(self.buf)).strip()
            self.buf = []
            self.heading = text
            self.sections.append({"heading": text, "paras": [], "bullets": []})
            self.mode = None
        elif tag in ("p", "li"):
            self._flush_text()
            if tag == "li":
                self._flush_items()
            self.mode = None

    def handle_data(self, data):
        if self.mode:
            self.buf.append(data)

    def close(self):
        super().close()
        self._flush_text()
        self._flush_items()
        return self.sections


def clean(summary_html: str):
    p = Sections()
    p.feed(summary_html or "")
    out = p.close()
    keep = []
    for s in out:
        paras = [html.unescape(t) for t in s["paras"] if t]
        bullets = [html.unescape(t) for t in s["bullets"] if t]
        if paras or bullets:
            keep.append({"heading": html.unescape(s["heading"]), "paras": paras, "bullets": bullets})
    return keep


def main() -> int:
    if not RAW.exists():
        print(f"missing {RAW}; download the daily XML first", file=sys.stderr)
        return 1
    root = ET.parse(RAW).getroot()
    topics = []
    for e in root:
        if e.get("language") != "English":
            continue
        summary = e.findtext("full-summary") or ""
        topics.append(
            {
                "id": e.get("id"),
                "title": e.get("title"),
                "url": e.get("url"),
                "alsoCalled": [a.text for a in e.findall("also-called") if a.text],
                "sections": clean(summary),
            }
        )
    topics.sort(key=lambda t: (t["title"] or "").lower())
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(topics, ensure_ascii=False, indent=1), encoding="utf-8")
    with_sections = sum(1 for t in topics if any(s["heading"] for s in t["sections"]))
    print(f"topics: {len(topics)}  with named sections: {with_sections}  -> {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
