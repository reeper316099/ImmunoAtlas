"""Write assets/data/cells_base.json from the verified, cached ontology release."""

import json
import pathlib

from download_cl import CACHE, HERE, load_release, verify
from extract_immune import extract
from validate_base import validate


def build(ontology: dict, wanted: dict[str, str], release: dict) -> dict:
    """Combine the extracted terms with provenance and attribution."""
    return {
        "source": {
            "name": "Cell Ontology",
            "version": release["version"],
            "url": release["url"],
            "sha256": release["sha256"],
            "license": release["license"],
            "licenseUrl": release["licenseUrl"],
            "attribution": (
                f"Names, definitions, synonyms and parent links from the Cell Ontology, release {release['version']}, "
                "CC BY 4.0. A subset of terms was selected and reformatted."
            ),
        },
        "terms": extract(ontology, wanted),
    }


def main() -> None:
    """Verify the cache, build, validate and write."""
    release = load_release()
    data = CACHE.read_bytes()
    verify(data, release)
    wanted = json.loads((HERE / "immune_terms.json").read_text())
    base = build(json.loads(data), wanted, release)
    errors = validate(base)
    if errors:
        raise SystemExit("\n".join(errors))
    out = pathlib.Path(HERE).parent / "assets" / "data" / "cells_base.json"
    out.write_text(json.dumps(base, indent=1, ensure_ascii=False, sort_keys=True) + "\n")
    print(f"wrote {len(base['terms'])} terms to {out.name}")


if __name__ == "__main__":
    main()
