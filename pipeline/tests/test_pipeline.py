"""Tests on a tiny hand-written graph with made-up ids, so expected results can be read by eye."""

import hashlib

import pytest

from build_base import build
from download_cl import verify
from validate_base import validate

P = "http://purl.obolibrary.org/obo/"


def node(n: int, label: str, **meta) -> dict:
    """Make one class node."""
    return {"id": f"{P}CL_{n:07d}", "lbl": label, "type": "CLASS", "meta": meta}


GRAPH = {
    "graphs": [
        {
            "nodes": [
                node(1, "parent cell"),
                node(
                    2,
                    "child cell",
                    definition={"val": "A test."},
                    synonyms=[{"pred": "hasExactSynonym", "val": "kid"}, {"pred": "hasBroadSynonym", "val": "thing"}],
                ),
                node(3, "old cell", deprecated=True),
            ],
            "edges": [{"sub": f"{P}CL_0000002", "pred": "is_a", "obj": f"{P}CL_0000001"}],
        }
    ]
}
RELEASE = {"version": "t", "url": "u", "sha256": "s", "license": "l", "licenseUrl": "lu"}


def test_extracts_exact_synonyms_and_parents():
    base = build(GRAPH, {"CL:0000002": "child cell"}, RELEASE)
    assert base["terms"] == [
        {
            "id": "CL:0000002",
            "label": "child cell",
            "definition": "A test.",
            "synonyms": ["kid"],
            "parents": [{"id": "CL:0000001", "label": "parent cell"}],
        }
    ]
    assert validate(base) == []


@pytest.mark.parametrize(
    ("wanted", "message"),
    [
        ({"CL:0000009": "x"}, "not found"),
        ({"CL:0000003": "old cell"}, "obsolete"),
        ({"CL:0000001": "renamed"}, "expected"),
    ],
)
def test_refuses_missing_obsolete_or_renamed_terms(wanted, message):
    with pytest.raises(ValueError, match=message):
        build(GRAPH, wanted, RELEASE)


def test_validate_reports_broken_output():
    errors = validate({"source": {}, "terms": [{"id": "bad", "label": ""}]})
    assert "bad id 'bad'" in errors
    assert "source.version is missing" in errors


def test_verify_rejects_a_changed_file():
    release = {"bytes": 3, "sha256": hashlib.sha256(b"abc").hexdigest()}
    verify(b"abc", release)
    with pytest.raises(ValueError, match="checksum"):
        verify(b"abd", release)
    with pytest.raises(ValueError, match="size"):
        verify(b"abcd", release)
