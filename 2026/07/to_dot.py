#!/usr/bin/env python3
"""Convert input.txt into a Graphviz dot file.

Usage: python3 to_dot.py [input.txt] > graph.dot
Render: dot -Tsvg graph.dot -o graph.svg   (or sfdp/neato for large graphs)

Edges point from the node(s) a position depends on to the dependent node:
  - "X is at x,y"          -> X drawn as a filled box labelled with its coords
  - "X is dx,dy from Y"    -> solid edge Y -> X labelled with the offset
  - "X is between A and B" -> dashed edges A -> X and B -> X
"""
import re
import sys

AT = re.compile(r"^(\w+) is at (-?\d+),(-?\d+)$")
OFF = re.compile(r"^(\w+) is ([-+]\d+),([-+]\d+) from (\w+)$")
BETWEEN = re.compile(r"^(\w+) is between (\w+) and (\w+)$")


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else "input.txt"
    out = [
        "digraph G {",
        "  rankdir=LR;",
        '  node [shape=ellipse, fontname="Helvetica"];',
        '  edge [fontname="Helvetica", fontsize=9];',
    ]
    with open(path) as f:
        for n, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            if m := AT.match(line):
                name, x, y = m.groups()
                out.append(
                    f'  {name} [shape=box, style=filled, fillcolor=lightblue, '
                    f'label="{name}\\n({x},{y})"];'
                )
            elif m := OFF.match(line):
                name, dx, dy, ref = m.groups()
                out.append(f'  {ref} -> {name} [label="{dx},{dy}"];')
            elif m := BETWEEN.match(line):
                name, a, b = m.groups()
                out.append(f"  {a} -> {name} [style=dashed, color=gray40];")
                out.append(f"  {b} -> {name} [style=dashed, color=gray40];")
            else:
                sys.exit(f"line {n}: unrecognized: {line!r}")
    out.append("}")
    print("\n".join(out))


if __name__ == "__main__":
    main()
