#!/usr/bin/env python3
"""QOSAMI-TOURA Wealth Scan — discover PUBLIC addresses in owner's own
code/files and check balances watch-only. No seed, no private keys.
Owner: Sami Slman Toura."""
import json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
PATTERNS = {
 "BTC": re.compile(r"\bbc1[a-z0-9]{25,60}\b"),
 "ETH": re.compile(r"\b0x[a-fA-F0-9]{40}\b"),
 "TON": re.compile(r"\b(?:EQ|UQ)[A-Za-z0-9_-]{46}\b"),
}
SKIP = {"0x0000000000000000000000000000000000000000"}
def scan(roots):
    found = {}
    for root in roots:
        for p in Path(root).rglob("*"):
            if p.is_dir() or ".git" in p.parts or p.stat().st_size > 2_000_000:
                continue
            try: text = p.read_text(errors="ignore")
            except Exception: continue
            for chain, pat in PATTERNS.items():
                for m in pat.findall(text):
                    if m not in SKIP:
                        found.setdefault((chain, m), str(p))
    return found
if __name__ == "__main__":
    roots = sys.argv[1:] or [str(Path.home() / "QOSAMI-DEV")]
    found = scan(roots)
    out = Path.home() / "QOSAMI-DEV" / "identity" / "discovered-addresses.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    data = [{"chain": c, "address": a, "source": s} for (c, a), s in sorted(found.items())]
    out.write_text(json.dumps({"owner": "Sami Slman Toura", "addresses": data}, indent=2))
    print(f"discovered {len(data)} public addresses -> {out}")
    for d in data[:50]: print(d["chain"], d["address"], d["source"])
