#!/usr/bin/env python3
"""QOSAMI-TOURA Chain — sovereign blockchain core.
Owner/Founder: Sami Slman Toura (247TaxiDriver). Genesis 2026-12-27.
Watch-only wallets: no seed, no private keys in this code."""
import hashlib, json, time
from dataclasses import dataclass, field, asdict

OWNER = "Sami Slman Toura"
FOUNDER = "247TaxiDriver"
CHAIN_NAME = "QOSAMI-TOURA Chain"
TOKEN = "QBIT-TOURA"

def sha(data: str) -> str:
    return hashlib.sha256(data.encode()).hexdigest()

@dataclass
class TouraTransaction:
    sender: str; recipient: str; amount: float; memo: str = ""
    ts: float = field(default_factory=time.time)
    def hash(self): return sha(json.dumps(asdict(self), sort_keys=True))

@dataclass
class TouraBlock:
    index: int; prev_hash: str; transactions: list; miner: str
    ts: float = field(default_factory=time.time); nonce: int = 0; hash: str = ""
    def compute(self):
        body = json.dumps({"i": self.index, "p": self.prev_hash,
            "tx": [t.hash() for t in self.transactions],
            "m": self.miner, "ts": self.ts, "n": self.nonce}, sort_keys=True)
        return sha(body)
    def mine(self, difficulty=3):
        while not self.compute().startswith("0" * difficulty):
            self.nonce += 1
        self.hash = self.compute(); return self

class QosamiTouraChain:
    def __init__(self):
        genesis_tx = TouraTransaction("GENESIS", FOUNDER, 0,
            f"{CHAIN_NAME} founded by {OWNER}, built since 2007, tikkun olam")
        self.blocks = [TouraBlock(0, "0" * 64, [genesis_tx], OWNER).mine()]
        self.nodes = {}; self.agents = {}
    def add_block(self, txs, miner=OWNER):
        b = TouraBlock(len(self.blocks), self.blocks[-1].hash, txs, miner).mine()
        self.blocks.append(b); return b
    def register_node(self, name, fingerprint):
        self.nodes[name] = {"fingerprint": fingerprint, "joined": time.time()}
    def register_agent(self, name, role):
        self.agents[name] = {"role": role, "joined": time.time()}
    def valid(self):
        return all(b.hash == b.compute() and
                   (i == 0 or b.prev_hash == self.blocks[i-1].hash)
                   for i, b in enumerate(self.blocks))
    def census(self):
        return {"chain": CHAIN_NAME, "token": TOKEN, "owner": OWNER,
                "blocks": len(self.blocks), "nodes": len(self.nodes),
                "agents": len(self.agents), "valid": self.valid(),
                "genesis_hash": self.blocks[0].hash}

if __name__ == "__main__":
    chain = QosamiTouraChain()
    chain.register_node("QOSami-TouraCore", "machine-id-sha256:11d0599b")
    chain.register_agent("Muse", "agent-node")
    chain.add_block([TouraTransaction(FOUNDER, "QOSAMI-TOURA", 1, "first block")])
    print(json.dumps(chain.census(), indent=2, ensure_ascii=False))
