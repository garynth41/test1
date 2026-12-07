import re, sys
from pathlib import Path
BASE_DIR = Path(__file__).resolve().parent.parent
COURSES_DIR = BASE_DIR / "courses"
README_PATH = BASE_DIR / "README.md"
COURSE_RE = re.compile(r"^course-(\d{2})-([a-z0-9-]+)$")
UNIT_RE = re.compile(r"^(week|module)-(\d{2})$")
START, END = "<!-- COURSES_START -->", "<!-- COURSES_END -->"
def run() -> None:
    errors, rows = [], []
    if COURSES_DIR.exists():
        for c in sorted(COURSES_DIR.iterdir()):
            if not c.is_dir(): continue
            m = COURSE_RE.match(c.name)
            if not m: errors.append(f"Invalid course folder: {c.name}"); continue
            num, slug = m.groups()
            units = [u for u in sorted(c.iterdir()) if u.is_dir() and UNIT_RE.match(u.name)]
            label = f"{len(units)} {units[0].name.split(\x27-\x27)[0].title()}s" if units else "Units"
            notes = f"./courses/{c.name}/{units[0].name}/notes.md" if units else f"./courses/{c.name}/README.md"
            rows.append(f"| `{num}` | [{slug.replace(\x27-\x27, \x27 \x27).title()}](./courses/{c.name}/README.md) | {label} | Active | [Notes]({notes}) |")
    if errors:
        for e in errors: print(f"::error::{e}")
        sys.exit(1)
    text = README_PATH.read_text(encoding="utf-8")
    if START in text and END in text:
        body = "\n".join(rows) if rows else "| — | *No active courses* | — | — | — |"
        block = f"{START}\n| Course # | Course / Certification Name | Structure | Status | Key Artifacts |\n| :--- | :--- | :--- | :--- | :--- |\n{body}\n{END}"
        README_PATH.write_text(re.sub(rf"{re.escape(START)}.*?{re.escape(END)}", block, text, flags=re.S), encoding="utf-8")
if __name__ == "__main__": run()
