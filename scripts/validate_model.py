"""Validate that the semantic model, sample data and theme agree.

Checks, with no Power BI install needed:
- every JSON file in the repo parses (theme, PBIR/PBIP definitions)
- each TMDL table's columns match the header of its sample CSV
- sample values match the column's TMDL dataType (int64, boolean, dateTime)
- severity and status use the values the report expects
- every relationship's "from" values exist in the "to" column
"""
from __future__ import annotations

import csv
import json
import re
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TABLES = ROOT / "AppSec.SemanticModel" / "definition" / "tables"
SAMPLES = {
    "Vulnerabilities": ROOT / "data" / "sample" / "vulnerabilities.csv",
    "Date": ROOT / "data" / "sample" / "date_dimension.csv",
}
ALLOWED = {
    ("Vulnerabilities", "severity"): {"Critical", "High", "Medium", "Low"},
    ("Vulnerabilities", "status"): {"Open", "Closed"},
}

errors: list[str] = []


def parse_tmdl_columns(path: Path) -> dict[str, str]:
    """Return {sourceColumn: dataType} for a TMDL table file."""
    columns: dict[str, str] = {}
    data_type = None
    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if stripped.startswith("column "):
            data_type = None
        elif stripped.startswith("dataType:"):
            data_type = stripped.split(":", 1)[1].strip()
        elif stripped.startswith("sourceColumn:"):
            columns[stripped.split(":", 1)[1].strip()] = data_type or "string"
    return columns


def check_value(table: str, column: str, data_type: str, value: str, row: int) -> None:
    if value == "":
        return  # blanks are allowed (e.g. closed_date on open findings)
    where = f"{table}.{column} row {row}: {value!r}"
    if data_type == "int64" and not re.fullmatch(r"-?\d+", value):
        errors.append(f"{where} is not an integer")
    elif data_type == "boolean" and value not in {"true", "false"}:
        errors.append(f"{where} is not true/false")
    elif data_type == "dateTime":
        try:
            date.fromisoformat(value)
        except ValueError:
            errors.append(f"{where} is not an ISO date")
    allowed = ALLOWED.get((table, column))
    if allowed and value not in allowed:
        errors.append(f"{where} is not one of {sorted(allowed)}")


def main() -> int:
    for path in ROOT.rglob("*.json"):
        if ".git" in path.parts:
            continue
        try:
            json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"{path.relative_to(ROOT)}: invalid JSON ({exc})")

    loaded: dict[str, list[dict[str, str]]] = {}
    for table, sample in SAMPLES.items():
        columns = parse_tmdl_columns(TABLES / f"{table}.tmdl")
        with sample.open(newline="", encoding="utf-8") as handle:
            reader = csv.DictReader(handle)
            header = reader.fieldnames or []
            rows = list(reader)
        loaded[table] = rows
        missing = set(columns) - set(header)
        extra = set(header) - set(columns)
        if missing:
            errors.append(f"{sample.name}: missing columns {sorted(missing)} defined in {table}.tmdl")
        if extra:
            errors.append(f"{sample.name}: columns {sorted(extra)} not defined in {table}.tmdl")
        for index, row in enumerate(rows, start=2):
            for column, data_type in columns.items():
                if column in row:
                    check_value(table, column, data_type, row[column], index)

    relationships = (TABLES.parent / "relationships.tmdl").read_text(encoding="utf-8")
    for src, dst in re.findall(r"fromColumn:\s*(\S+)\s+toColumn:\s*(\S+)", relationships):
        (src_table, src_col), (dst_table, dst_col) = src.split("."), dst.split(".")
        if src_table in loaded and dst_table in loaded:
            targets = {row[dst_col] for row in loaded[dst_table]}
            orphans = {row[src_col] for row in loaded[src_table]} - targets
            if orphans:
                errors.append(f"{src} values missing from {dst}: {sorted(orphans)}")

    for message in errors:
        print(f"ERROR: {message}")
    print(f"{len(errors)} problem(s) found" if errors else "Model, sample data and JSON are consistent.")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
