#!/usr/bin/env python3
"""Behavioural checker for the Solidity Real-Projects course.

Unlike answer-matching checkers, this compiles the student's contract and
runs the chapter's Foundry tests against it. Any implementation with the
right behaviour passes, even if it differs from the reference answer.

Usage:
    python3 checker/check.py list
    python3 checker/check.py show L01C01
    python3 checker/check.py check L01C01 path/to/Student.sol
    python3 checker/check.py verify-all

Stdlib only. Forge is resolved from $FORGE, PATH, then ~/.foundry/bin/forge.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LESSONS_DIR = ROOT / "lessons" / "en"
CODE_DIR = ROOT / "code"
FORGE_TIMEOUT = 180

FOUNDRY_TOML = """[profile.default]
src = "src"
test = "test"
out = "out"
solc_version = "0.8.24"
optimizer = false
"""


def find_forge():
    env = os.environ.get("FORGE")
    if env and Path(env).exists():
        return env
    on_path = shutil.which("forge")
    if on_path:
        return on_path
    candidate = Path.home() / ".foundry" / "bin" / "forge"
    if candidate.exists():
        return str(candidate)
    return None


def parse_frontmatter(text):
    meta = {}
    if not text.startswith("---"):
        return meta, text
    end = text.find("\n---", 3)
    if end == -1:
        return meta, text
    block = text[3:end]
    body = text[end + 4:]
    for line in block.splitlines():
        line = line.strip()
        if not line or ":" not in line:
            continue
        key, _, value = line.partition(":")
        key, value = key.strip(), value.strip()
        if value.startswith("[") and value.endswith("]"):
            meta[key] = [v.strip().strip("'\"") for v in value[1:-1].split(",") if v.strip()]
        elif value.isdigit():
            meta[key] = int(value)
        else:
            meta[key] = value.strip("'\"")
    return meta, body


def section_items(body, heading):
    """Numbered/bulleted list items under a ## heading."""
    m = re.search(rf"^##\s+{re.escape(heading)}\s*$(.*?)(?=^##\s|\Z)",
                  body, re.M | re.S | re.I)
    if not m:
        return []
    items = []
    for raw in m.group(1).splitlines():
        # A list item starts at column 0; indented lines are wrapped
        # continuations of the previous item (e.g. "reserveIn\n   * 1000").
        start = re.match(r"^(\d+[.)]|[-*])\s+(.*)$", raw)
        if start:
            items.append(start.group(2).strip())
        elif raw.strip() and items:
            items[-1] = items[-1] + " " + raw.strip()
    return items


def section_text(body, heading):
    m = re.search(rf"^##\s+{re.escape(heading)}\s*$(.*?)(?=^##\s|\Z)",
                  body, re.M | re.S | re.I)
    return m.group(1).strip() if m else ""


def section_example(body):
    """Worked example under ## Example: intro sentence + fenced solidity.

    Returns {"intro": str, "code": str}. The example teaches the chapter's
    pattern in a different domain; it is never the answer.
    """
    raw = section_text(body, "Example")
    if not raw:
        return {"intro": "", "code": ""}
    m = re.search(r"```(?:solidity|sol)?\s*\n(.*?)```", raw, re.S)
    if not m:
        return {"intro": raw, "code": ""}
    intro = raw[:m.start()].strip()
    return {"intro": intro, "code": m.group(1).strip("\n")}


def discover_chapters():
    chapters = []
    if not LESSONS_DIR.exists():
        return chapters
    for md in sorted(LESSONS_DIR.glob("*/*.md"),
                     key=lambda p: (int(p.parent.name), int(p.stem))):
        text = md.read_text(encoding="utf-8")
        meta, body = parse_frontmatter(text)
        lesson = int(meta.get("lesson", md.parent.name))
        chapter = int(meta.get("chapter", md.stem))
        cid = meta.get("id") or f"L{lesson:02d}C{chapter:02d}"
        base = CODE_DIR / f"lesson-{lesson}" / f"chapter-{chapter}"
        chapters.append({
            "id": cid,
            "lesson": lesson,
            "chapter": chapter,
            "title": meta.get("title", ""),
            "concept": meta.get("concept", ""),
            "projects": meta.get("projects", []),
            "difficulty": meta.get("difficulty", ""),
            "contract_name": meta.get("contract_name", ""),
            "markdown": str(md.relative_to(ROOT)),
            "starting_code_path": str((base / "starting" / "Contract.sol").relative_to(ROOT)),
            "answer_code_path": str((base / "answer" / "Contract.sol").relative_to(ROOT)),
            "test_path": str((base / "test" / "Contract.t.sol").relative_to(ROOT)),
            "explanation": section_text(body, "The concept"),
            "real_project": section_text(body, "Where this appears in the real project"),
            "example": section_example(body),
            "tasks": section_items(body, "Tasks"),
            "hints": section_items(body, "Hints"),
            "security_note": section_text(body, "Security note"),
        })
    return chapters


def get_chapter(chapter_id):
    for ch in discover_chapters():
        if ch["id"].upper() == chapter_id.upper():
            return ch
    return None


def trim_output(text, limit=4000):
    text = (text or "").strip()
    if len(text) <= limit:
        return text
    return text[:limit] + "\n... [output trimmed]"


def run_forge(student_code, chapter, mode="test"):
    """Assemble a temp Foundry project and run forge build/test."""
    forge = find_forge()
    if not forge:
        return {"ok": False, "error": "forge not found (set $FORGE or install Foundry)",
                "output": ""}
    test_file = ROOT / chapter["test_path"]
    if mode == "test" and not test_file.exists():
        return {"ok": False, "error": f"missing test file {chapter['test_path']}", "output": ""}
    with tempfile.TemporaryDirectory(prefix="srp-check-") as tmp:
        proj = Path(tmp)
        (proj / "src").mkdir()
        (proj / "test").mkdir()
        (proj / "foundry.toml").write_text(FOUNDRY_TOML)
        (proj / "src" / "Contract.sol").write_text(student_code, encoding="utf-8")
        if mode == "test":
            shutil.copy(test_file, proj / "test" / "Contract.t.sol")
        cmd = [forge, "test" if mode == "test" else "build", "-v"]
        try:
            proc = subprocess.run(cmd, cwd=proj, capture_output=True,
                                  text=True, timeout=FORGE_TIMEOUT)
        except subprocess.TimeoutExpired:
            return {"ok": False, "error": "forge timed out", "output": ""}
        output = trim_output(proc.stdout + "\n" + proc.stderr)
        passed = failed = 0
        summaries = re.findall(r"(\d+) passed; (\d+) failed", proc.stdout)
        if summaries:
            passed, failed = int(summaries[-1][0]), int(summaries[-1][1])
        else:
            passed = len(re.findall(r"\[PASS\]", proc.stdout))
        return {"ok": proc.returncode == 0, "tests_passed": passed,
                "tests_failed": failed, "output": output}


def check_code(chapter_id, code):
    chapter = get_chapter(chapter_id)
    if not chapter:
        return {"ok": False, "chapter_id": chapter_id, "error": "unknown chapter"}
    result = run_forge(code, chapter, mode="test")
    result["chapter_id"] = chapter["id"]
    result["title"] = chapter["title"]
    return result


def cmd_list():
    chapters = discover_chapters()
    for ch in chapters:
        print(f"{ch['id']}  L{ch['lesson']}.{ch['chapter']}  {ch['title']}  "
              f"[{', '.join(ch['projects'])}]")
    print(f"\n{len(chapters)} chapters")
    return 0


def cmd_show(chapter_id):
    ch = get_chapter(chapter_id)
    if not ch:
        print(f"unknown chapter: {chapter_id}", file=sys.stderr)
        return 1
    starter = ROOT / ch["starting_code_path"]
    view = {k: v for k, v in ch.items() if k != "answer_code_path"}
    view["starting_code"] = starter.read_text(encoding="utf-8") if starter.exists() else ""
    print(json.dumps(view, indent=2))
    return 0


def cmd_check(chapter_id, student_path):
    path = Path(student_path)
    if not path.exists():
        print(f"file not found: {student_path}", file=sys.stderr)
        return 1
    result = check_code(chapter_id, path.read_text(encoding="utf-8"))
    print(json.dumps(result, indent=2))
    return 0 if result.get("ok") else 1


def cmd_verify_all():
    chapters = discover_chapters()
    failures = []
    total_tests = 0
    for ch in chapters:
        answer = ROOT / ch["answer_code_path"]
        starter = ROOT / ch["starting_code_path"]
        if not answer.exists() or not starter.exists():
            failures.append(f"{ch['id']}: missing answer/starter file")
            print(f"{ch['id']} MISSING FILES")
            continue
        ans = run_forge(answer.read_text(encoding="utf-8"), ch, mode="test")
        total_tests += ans.get("tests_passed", 0)
        start = run_forge(starter.read_text(encoding="utf-8"), ch, mode="build")
        status = []
        status.append("answer:PASS" if ans["ok"] else "answer:FAIL")
        status.append("starter-compiles:PASS" if start["ok"] else "starter-compiles:FAIL")
        print(f"{ch['id']} {' '.join(status)} tests={ans.get('tests_passed', 0)}")
        if not ans["ok"]:
            failures.append(f"{ch['id']} answer failed:\n{ans.get('output','')}")
        if not start["ok"]:
            failures.append(f"{ch['id']} starter does not compile:\n{start.get('output','')}")
    print(f"\n{len(chapters)} chapters, {total_tests} answer tests passed, "
          f"{len(failures)} failures")
    for f in failures:
        print("\n--- FAILURE ---\n" + f)
    return 0 if not failures and chapters else 1


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 1
    cmd = argv[1]
    if cmd == "list":
        return cmd_list()
    if cmd == "show" and len(argv) == 3:
        return cmd_show(argv[2])
    if cmd == "check" and len(argv) == 4:
        return cmd_check(argv[2], argv[3])
    if cmd == "verify-all":
        return cmd_verify_all()
    print(__doc__)
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
