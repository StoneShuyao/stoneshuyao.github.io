#!/usr/bin/env python3
"""Remove TeX source file names from a *new copy* of an unsigned PDF."""
import argparse
from pathlib import Path
import tempfile

try:
    import pikepdf
    import pymupdf
except ImportError:
    raise SystemExit("Use a Python environment with pikepdf and PyMuPDF installed.")


def figure_objects(pdf):
    for obj in pdf.objects:
        if isinstance(obj, (pikepdf.Dictionary, pikepdf.Stream)) and "/PTEX.FileName" in obj:
            yield obj


def verify(original, candidate):
    with pikepdf.open(candidate) as pdf:
        if any(True for _ in figure_objects(pdf)):
            raise ValueError("Found a remaining PTEX file name")
    with pymupdf.open(original) as old, pymupdf.open(candidate) as new:
        if len(old) != len(new):
            raise ValueError("Page count changed")
        for i, (a, b) in enumerate(zip(old, new), 1):
            def links(page):
                return [(link.get("uri"), link.get("page"), link.get("from")) for link in page.get_links()]
            if a.get_text() != b.get_text() or links(a) != links(b):
                raise ValueError(f"Text or link mismatch on page {i}")
            if a.rect != b.rect or a.get_pixmap(dpi=115).samples != b.get_pixmap(dpi=115).samples:
                raise ValueError(f"Rendering mismatch on page {i}")
        return len(old)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path, help="New PDF path. Existing files are never overwritten.")
    args = parser.parse_args()
    if args.output.exists() or args.output.suffix.lower() != ".pdf":
        parser.error("Choose a new .pdf filename")
    with tempfile.TemporaryDirectory(dir=args.output.parent) as directory:
        candidate = Path(directory) / "copy.pdf"
        with pikepdf.open(args.source) as pdf:
            if pdf.is_encrypted or "/Perms" in pdf.Root or "/AcroForm" in pdf.Root:
                parser.error("Use an unsigned, unencrypted paper without form fields")
            targets = list(figure_objects(pdf))
            if not targets:
                parser.error("No /PTEX.FileName entries found")
            for obj in targets:
                del obj["/PTEX.FileName"]
            pdf.save(candidate)
        pages = verify(args.source, candidate)
        with args.output.open("xb") as f:
            f.write(candidate.read_bytes())
    print(f"Removed {len(targets)} TeX file names. Verified {pages} pages in {args.output}")


if __name__ == "__main__":
    main()
