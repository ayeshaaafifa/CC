#!/usr/bin/env python3
"""Build a sanitized HTML summary: counts and states only, never raw log lines."""
import hashlib
import html
import pathlib
import sys

case_dir = pathlib.Path(sys.argv[1])
output = pathlib.Path(sys.argv[2])
allowed = set(sys.argv[3].split(","))


def read(bundle, name):
    path = bundle / name
    return path.read_text(errors="replace") if path.exists() else ""


def verified(bundle):
    listed = set()
    for line in read(bundle, "MANIFEST.sha256").splitlines():
        digest, name = line.split("  ", 1)
        path = bundle / name
        if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            return "FAILED"
        listed.add(path.name)
    present = {p.name for p in bundle.iterdir()} - {"MANIFEST.sha256"}
    return "verified" if listed and listed == present else "FAILED"


rows = []
for bundle in sorted(case_dir.glob("*/*")):
    users = []
    for line in read(bundle, "users.txt").splitlines():
        name, uid = line.split(":")[:2]
        if 1000 <= int(uid) < 65534 and name not in allowed:
            users.append(name)
    ports = set()
    for line in read(bundle, "ss.txt").splitlines()[1:]:
        fields = line.split()
        if len(fields) > 4:
            ports.add(int(fields[4].rsplit(":", 1)[1]))
    rows.append([
        bundle.parent.name,
        bundle.name,
        read(bundle, "phase.txt").strip(),
        read(bundle, "service.txt").strip(),
        ", ".join(users) or "none",
        ", ".join(str(p) for p in sorted(ports)),
        str(len(read(bundle, "failed_logins.txt").splitlines())),
        verified(bundle),
    ])

headings = ["Host", "Collected (UTC)", "Phase", "Nginx", "Unexpected users",
            "Listening ports", "Failed logins", "Manifest"]


def row(cells, tag):
    return "<tr>" + "".join(f"<{tag}>{html.escape(c)}</{tag}>" for c in cells) + "</tr>"


page = [
    "<!doctype html><meta charset='utf-8'><title>Incident summary</title>",
    "<style>body{font-family:sans-serif;margin:2rem}table{border-collapse:collapse}"
    "td,th{border:1px solid #999;padding:6px 10px;text-align:left}</style>",
    f"<h1>Sanitized incident summary: {html.escape(case_dir.name)}</h1>",
    "<table>", row(headings, "th"),
    *[row(r, "td") for r in rows],
    "</table>",
]
output.write_text("\n".join(page))
