"""Human-recording coverage: which speakable strings have a pronunciation
file on Wikidata German lexeme forms (P443, mostly Lingua Libre / Commons).

Usage (repo root, any Python 3):  python3 tool/tts_research/wikidata_coverage.py
Writes build/tts_research/wikidata_de_audio.json (7 MB, not committed).
"""
import collections
import json
import re
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE.parents[1] / "build" / "tts_research" / "wikidata_de_audio.json"
QUERY = """SELECT ?rep ?audio WHERE {
  ?l dct:language wd:Q188; ontolex:lexicalForm ?f.
  ?f ontolex:representation ?rep; wdt:P443 ?audio.
  FILTER(lang(?rep)="de")
}"""


def main() -> None:
    url = "https://query.wikidata.org/sparql?format=json&query=" + urllib.parse.quote(QUERY)
    req = urllib.request.Request(url, headers={"User-Agent": "stufe-tts-research/0.1"})
    rows = json.load(urllib.request.urlopen(req, timeout=180))["results"]["bindings"]
    audio: dict[str, list[str]] = {}
    for b in rows:
        audio.setdefault(b["rep"]["value"], []).append(b["audio"]["value"])
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(audio, ensure_ascii=False))
    print("German forms with audio:", len(audio))
    total, hit = collections.Counter(), collections.Counter()
    for e in json.loads((HERE / "enumerate" / "speakable.json").read_text()):
        t = e["text"]
        if " " in t and not re.match(r"^(der|die|das) \S+$", t):
            continue
        kind = ("letter" if "letter-name" in e["kinds"]
                else "minimal" if "minimal-pair-word" in e["kinds"] else "word")
        total[kind] += 1
        bare = re.sub(r"^(der|die|das) ", "", t)
        if audio.get(bare) or audio.get(t):
            hit[kind] += 1
    for k in total:
        print(f"{k}: {hit[k]}/{total[k]}")


if __name__ == "__main__":
    main()
