"""Pull a hand-picked list of immune cell terms out of the ontology graph."""

PREFIX = "http://purl.obolibrary.org/obo/"


def curie(iri: str) -> str:
    """Turn an ontology IRI into a short id such as CL:0000775."""
    return iri.removeprefix(PREFIX).replace("_", ":", 1)


def extract(ontology: dict, wanted: dict[str, str]) -> list[dict]:
    """Return one record per wanted id; `wanted` maps id to the label we expect it to have.

    Fails on a missing, obsolete or renamed term so a new release cannot change meaning silently.
    """
    graph = ontology["graphs"][0]
    nodes = {curie(n["id"]): n for n in graph["nodes"] if n.get("type") == "CLASS"}
    parents: dict[str, set[str]] = {}
    for edge in graph["edges"]:
        if edge["pred"] == "is_a":
            parents.setdefault(curie(edge["sub"]), set()).add(curie(edge["obj"]))

    records = []
    problems = []
    for term_id, expected in sorted(wanted.items()):
        node = nodes.get(term_id)
        if node is None:
            problems.append(f"{term_id}: not found")
            continue
        meta = node.get("meta", {})
        if meta.get("deprecated"):
            problems.append(f"{term_id}: obsolete")
            continue
        if node.get("lbl") != expected:
            problems.append(f"{term_id}: label is {node.get('lbl')!r}, expected {expected!r}")
            continue
        records.append(
            {
                "id": term_id,
                "label": node["lbl"],
                "definition": meta.get("definition", {}).get("val"),
                # Only exact synonyms are safe to treat as other names for the same cell.
                "synonyms": sorted({s["val"] for s in meta.get("synonyms", []) if s["pred"] == "hasExactSynonym"}),
                "parents": [
                    {"id": p, "label": nodes[p]["lbl"]}
                    for p in sorted(parents.get(term_id, ()))
                    if p.startswith("CL:") and p in nodes
                ],
            }
        )
    if problems:
        raise ValueError("; ".join(problems))
    return records
