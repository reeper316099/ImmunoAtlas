"""Sanity checks on the generated cells_base.json."""

import json
import pathlib
import re
import sys

ID = re.compile(r"^CL:\d{7}$")


def validate(base: dict) -> list[str]:
    """Return a list of problems; empty means valid."""
    errors = []
    for key in ("version", "url", "sha256", "license", "attribution"):
        if not base.get("source", {}).get(key):
            errors.append(f"source.{key} is missing")
    seen = set()
    for term in base.get("terms", []):
        term_id = term.get("id", "")
        if not ID.match(term_id):
            errors.append(f"bad id {term_id!r}")
        if term_id in seen:
            errors.append(f"duplicate id {term_id}")
        seen.add(term_id)
        if not term.get("label"):
            errors.append(f"{term_id}: no label")
    if not seen:
        errors.append("no terms")
    return errors


def main() -> None:
    """Validate the committed output file."""
    path = pathlib.Path(__file__).parent.parent / "assets" / "data" / "cells_base.json"
    errors = validate(json.loads(path.read_text()))
    for error in errors:
        print(error)
    print("cells_base.json: " + ("FAILED" if errors else "OK"))
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
