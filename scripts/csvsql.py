"""Run one SQL query on a CSV/TSV file, with only the Python standard library.

Used by :DQ in Neovim when the DuckDB CLI is not installed:
    python3 -I csvsql.py <file> <sql> [--no-header]
The file is loaded into an in-memory SQLite table called t. Columns whose
values are all integers or all numbers get INTEGER / REAL types, so
`score > 0.799` compares numbers. The delimiter is sniffed (comma, tab,
semicolon, pipe). Leading "##" lines (VCF meta) are skipped and a "#" at the
start of the header line is dropped (#CHROM -> CHROM). Whether the first
row is a header is guessed (see guess_header); without one, or with --no-header,
the columns are named column0, column1, ... like DuckDB does. Prints an
aligned table.
"""

import csv
import io
import sqlite3
import sys


def column_type(values):
    seen = [v for v in values if v != ""]
    if not seen:
        return "TEXT"
    for kind, conv in (("INTEGER", int), ("REAL", float)):
        try:
            for v in seen:
                conv(v)
            return kind
        except ValueError:
            pass
    return "TEXT"


def convert(value, kind):
    if value == "":
        return None
    if kind == "INTEGER":
        return int(value)
    if kind == "REAL":
        return float(value)
    return value


def is_number(value):
    try:
        float(value)
        return True
    except ValueError:
        return False


def guess_header(rows):
    """A header row if a column whose other values are all numbers has a
    non-number in the first row; also when no column is numeric (all text:
    can't tell, and a header is the common case)."""
    first, rest = rows[0], [r for r in rows[1:] if r]
    numeric = []
    for i in range(len(first)):
        values = [r[i] for r in rest if i < len(r) and r[i] != ""]
        if values and all(is_number(v) for v in values):
            numeric.append(i)
    if not numeric:
        return True
    return any(not is_number(first[i]) for i in numeric)


def main():
    args = [a for a in sys.argv[1:] if a != "--no-header"]
    force_no_header = len(args) != len(sys.argv) - 1
    if len(args) != 2:
        sys.exit("usage: csvsql.py <file> <sql> [--no-header]")
    path, sql = args

    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        lines = [line for line in f if not line.startswith("##")]
    if not lines:
        sys.exit(f"{path}: empty")
    hash_header = lines[0].startswith("#")
    if hash_header:
        lines[0] = lines[0][1:]

    sample = "".join(lines[:50])
    try:
        dialect = csv.Sniffer().sniff(sample, delimiters=",\t;|")
    except csv.Error:
        dialect = csv.excel_tab if "\t" in lines[0] else csv.excel
    rows = list(csv.reader(io.StringIO("".join(lines)), dialect))
    if force_no_header:
        has_header = False
    elif hash_header:
        has_header = True  # "#CHROM ..." style
    else:
        has_header = guess_header(rows)
    if has_header:
        header, data = rows[0], [r for r in rows[1:] if r]
    else:
        data = [r for r in rows if r]
        header = [f"column{i}" for i in range(max(len(r) for r in data))]

    # Unique, non-empty column names
    names, used = [], set()
    for i, name in enumerate(header):
        name = name.strip() or f"col{i + 1}"
        base, n = name, 2
        while name.lower() in used:
            name, n = f"{base}_{n}", n + 1
        used.add(name.lower())
        names.append(name)
    width = len(names)
    data = [(r + [""] * width)[:width] for r in data]

    kinds = [column_type([r[i] for r in data]) for i in range(width)]
    con = sqlite3.connect(":memory:")
    cols = ", ".join('"{}" {}'.format(n.replace('"', '""'), k) for n, k in zip(names, kinds))
    con.execute(f"create table t ({cols})")
    con.executemany(
        f"insert into t values ({', '.join('?' * width)})",
        ([convert(v, k) for v, k in zip(r, kinds)] for r in data),
    )

    try:
        cur = con.execute(sql)
    except sqlite3.Error as e:
        sys.exit(f"SQLite: {e}\nSQL: {sql}\nColumns: {', '.join(names)}")
    if cur.description is None:
        return
    out_names = [d[0] for d in cur.description]
    out = [["" if v is None else str(v) for v in row] for row in cur.fetchall()]
    widths = [max([len(n)] + [len(r[i]) for r in out]) for i, n in enumerate(out_names)]

    def fmt(cells):
        return "  ".join(c.ljust(w) for c, w in zip(cells, widths)).rstrip()

    print(fmt(out_names))
    print(fmt(["-" * w for w in widths]))
    for r in out:
        print(fmt(r))
    print(f"({len(out)} row{'s' if len(out) != 1 else ''})")


if __name__ == "__main__":
    main()
