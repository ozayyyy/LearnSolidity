#!/usr/bin/env python3
"""Generate manifest.json — everything a frontend needs, WITHOUT answers.

Answers stay in code/lesson-N/chapter-M/answer/ and are never embedded
here, so a frontend built on the manifest cannot leak them.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "checker"))
import check as checker  # noqa: E402

LESSON_TITLES = {
    1: "State, Structs, Mappings, Events & Access Control",
    2: "ERC-20 the Real Way",
    3: "Multisig Wallet",
    4: "AMM: Reserves, Swaps & LP Shares",
    5: "Lending: Collateral, Interest & Liquidation",
    6: "Oracles: Reading Prices Safely",
    7: "Bridges & Cross-Chain Messaging",
    8: "Proxies & Upgrades",
    9: "Account Abstraction & Session Keys",
    10: "Governance, Staking & Security Capstone",
}


def main():
    chapters = checker.discover_chapters()
    lessons = {}
    for ch in chapters:
        starter = checker.ROOT / ch["starting_code_path"]
        entry = {k: v for k, v in ch.items() if k != "answer_code_path"}
        entry["starting_code"] = starter.read_text(encoding="utf-8") if starter.exists() else ""
        lessons.setdefault(ch["lesson"], {
            "lesson": ch["lesson"],
            "title": LESSON_TITLES.get(ch["lesson"], f"Lesson {ch['lesson']}"),
            "chapters": [],
        })["chapters"].append(entry)
    manifest = {
        "name": "Solidity from Real Projects",
        "version": 1,
        "description": "Task-by-task Solidity anchored in real protocols. "
                       "Checking is behavioural (compile + Foundry tests), not answer matching.",
        "chapter_count": len(chapters),
        "lessons": [lessons[k] for k in sorted(lessons)],
    }
    out = checker.ROOT / "manifest.json"
    out.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"wrote {out} with {len(chapters)} chapters in {len(lessons)} lessons")


if __name__ == "__main__":
    main()
