from pathlib import Path
import re

def adapt_sql(sql):
    sql = re.sub(
        r"^CREATE OR REPLACE VIEW \w+\.\w+ AS\s*",
        "",
        sql,
        flags=re.MULTILINE
    )

    sql = re.sub(
        r"\b(?:silver|gold)\.(\w+)",
        lambda match: "{{ ref('" + match.group(1) + "') }}",
        sql
    )

    return sql.strip().removesuffix(";") + "\n"


# Remaining Gold models

for file in sorted(Path("../sql/gold").glob("*.sql")):

    if int(file.name.split("_")[0]) < 9:
        continue

    name = file.stem.split("_", 1)[1]

    folder = "dimensions" if name.startswith("dim_") else "facts"

    destination = Path("models") / folder / f"{name}.sql"

    destination.write_text(
        adapt_sql(file.read_text(encoding="utf-8")),
        encoding="utf-8"
    )

    print(f"Migrated: {name}")


# Analytical marts

for file in sorted(Path("../sql/marts").glob("*.sql")):

    name = file.stem.split("_", 1)[1]

    destination = Path("models/marts") / f"{name}.sql"

    destination.write_text(
        adapt_sql(file.read_text(encoding="utf-8")),
        encoding="utf-8"
    )

    print(f"Migrated: {name}")