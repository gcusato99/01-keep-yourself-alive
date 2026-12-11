from pathlib import Path
import re

source_folder = Path("../sql/gold")
target_folder = Path("models/dimensions")

for file in sorted(source_folder.glob("*.sql")):

    if int(file.name.split("_")[0]) > 6:
        continue

    model_name = file.stem.split("_", 1)[1]
    sql = file.read_text(encoding="utf-8")

    sql = re.sub(
        r"^CREATE OR REPLACE VIEW gold\.\w+ AS\s*",
        "",
        sql,
        flags=re.MULTILINE
    )

    sql = sql.replace(
        "silver.stg_events",
        "{{ ref('stg_events') }}"
    )

    sql = sql.strip().removesuffix(";")

    destination = target_folder / f"{model_name}.sql"
    destination.write_text(sql + "\n", encoding="utf-8")

    print(f"Migrated: {model_name}")