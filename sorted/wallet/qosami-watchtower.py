#!/usr/bin/env python3
"""QOSAMI-TOURA Watchtower — watch-only. Public addresses only.
Never enter a seed phrase or private key. Owner: Sami Slman Toura."""
import hashlib, json, sys, urllib.request
from datetime import datetime, timezone
from pathlib import Path

BASE = Path.home() / "QOSAMI-DEV"
ADDR = BASE / "identity" / "public-addresses.json"
LEDGER = BASE / "logs" / "watchtower-ledger.jsonl"

def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "QOSAMI-TOURA-Watchtower/1.0"})
    with urllib.request.urlopen(req, timeout=20) as r:
        return json.loads(r.read())

def btc(addr):
    d = get(f"https://mempool.space/api/address/{addr}")
    s = d["chain_stats"]
    return (s["funded_txo_sum"] - s["spent_txo_sum"]) / 1e8

def eth(addr):
    d = get(f"https://api.blockcypher.com/v1/eth/main/addrs/{addr}/balance")
    return d["balance"] / 1e18

CHECK = {"BTC": btc, "ETH": eth}

def main():
    BASE.mkdir(parents=True, exist_ok=True)
    (BASE / "identity").mkdir(exist_ok=True); (BASE / "logs").mkdir(exist_ok=True)
    if not ADDR.exists():
        ADDR.write_text(json.dumps({"owner": "Sami Slman Toura", "addresses": []}, indent=2))
        print(f"Created {ADDR} — add PUBLIC addresses only, e.g. {{\"chain\":\"BTC\",\"address\":\"bc1...\",\"label\":\"CoolWallet\"}}")
        return
    data = json.loads(ADDR.read_text())
    prev = "GENESIS"
    if LEDGER.exists() and LEDGER.stat().st_size:
        prev = json.loads(LEDGER.read_text().splitlines()[-1])["hash"]
    for a in data.get("addresses", []):
        chain, addr = a["chain"].upper(), a["address"]
        try:
            bal = CHECK[chain](addr); status = "OK"
        except Exception as e:
            bal, status = None, f"ERROR {e}"
        entry = {"ts": datetime.now(timezone.utc).isoformat(), "owner": "Sami Slman Toura",
                 "chain": chain, "address": addr, "label": a.get("label", ""),
                 "balance": bal, "status": status, "prev": prev}
        entry["hash"] = hashlib.sha256(json.dumps(entry, sort_keys=True).encode()).hexdigest()
        with LEDGER.open("a") as f: f.write(json.dumps(entry) + "\n")
        prev = entry["hash"]
        print(chain, a.get("label", ""), bal, status, entry["hash"][:16])
    if not data.get("addresses"):
        print("No public addresses yet. Add one to", ADDR)

if __name__ == "__main__":
    main()
