import shutil, sys
from pathlib import Path
BASE_DIR = Path(__file__).resolve().parent.parent
TEMPLATE_COURSE = BASE_DIR / "_templates" / "course-template"
TEMPLATE_UNIT = TEMPLATE_COURSE / "module-or-week"
COURSES_DIR = BASE_DIR / "courses"
def create_course(course_num: int, slug: str, unit_type: str, count: int) -> None:
    course_dir = COURSES_DIR / f"course-{course_num:02d}-{slug}"
    course_dir.mkdir(parents=True, exist_ok=True)
    shutil.copy(TEMPLATE_COURSE / "README.md", course_dir / "README.md")
    for i in range(1, count + 1):
        shutil.copytree(TEMPLATE_UNIT, course_dir / f"{unit_type}-{i:02d}", dirs_exist_ok=True)
if __name__ == "__main__":
    if sys.argv[1] == "new-course":
        create_course(int(sys.argv[2]), sys.argv[3], sys.argv[4], int(sys.argv[5]))
    elif sys.argv[1] == "add-unit":
        shutil.copytree(TEMPLATE_UNIT, COURSES_DIR / sys.argv[2] / f"{sys.argv[3]}-{int(sys.argv[4]):02d}", dirs_exist_ok=True)
