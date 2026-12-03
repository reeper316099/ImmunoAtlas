"""Download the pinned Cell Ontology release and refuse it unless size and checksum match."""

import hashlib
import json
import pathlib
import urllib.request

HERE = pathlib.Path(__file__).parent
CACHE = HERE / "cache" / "cl-basic.json"


def load_release() -> dict:
    """Read the pinned release record."""
    return json.loads((HERE / "release.json").read_text())


def verify(data: bytes, release: dict) -> None:
    """Raise if the bytes are not exactly the pinned file."""
    if len(data) != release["bytes"]:
        raise ValueError(f"size {len(data)} does not match pinned {release['bytes']}")
    digest = hashlib.sha256(data).hexdigest()
    if digest != release["sha256"]:
        raise ValueError(f"checksum {digest} does not match the pinned release")


def main() -> None:
    """Fetch into the cache, or reuse a cached copy that still verifies."""
    release = load_release()
    if CACHE.exists():
        verify(CACHE.read_bytes(), release)
        print(f"cached copy of {release['version']} verified")
        return
    with urllib.request.urlopen(release["url"], timeout=120) as response:
        data = response.read()
    verify(data, release)
    CACHE.parent.mkdir(exist_ok=True)
    CACHE.write_bytes(data)
    print(f"downloaded {release['version']} ({len(data)} bytes), checksum verified")


if __name__ == "__main__":
    main()
