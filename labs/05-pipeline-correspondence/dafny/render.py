"""Typeset Dafny's output, optionally followed by commentary and fresh run results."""

import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import shutil
import re
import shlex
import subprocess
import sys
import xml.etree.ElementTree as ET


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--explain", action="store_true", help="Also generate a PDF with commentary and fresh proof results.")
args = parser.parse_args()

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUTPUT = ROOT / ".artifacts/lab-05/dafny"
SOURCE = HERE / "CSVRows.dfy"
DAFNY = shutil.which(os.environ.get("DAFNY", "dafny"))
Z3 = Path(os.environ.get("Z3", str(ROOT / ".tools/z3-4.12.1-x64-glibc-2.35/bin/z3"))).resolve()
if DAFNY is None or not Z3.is_file() or not shutil.which("pdflatex") or not shutil.which("mutool"):
    sys.exit("Tool error: Dafny, Z3, pdflatex, and mutool must be available.")


def run_logged(name, cwd, command):
    """Keep external-tool failures visible and retain the exact command and output."""
    log_path = OUTPUT / f"CSVRows.{name}.log"
    with log_path.open("w") as log:
        run = subprocess.run(command, cwd=cwd, stdout=log, stderr=subprocess.STDOUT, timeout=120)
    if run.returncode != 0:
        sys.exit(f"{name} failed: see {log_path}")
    print(f"{name}: passed", flush=True)
    return {"name": name, "cwd": str(cwd), "command": command, "exit": run.returncode}


def validate_layout(path):
    """Check the same physical text margins for the code-only and explained PDFs."""
    pages = ET.parse(path).getroot().findall("page")
    if not pages:
        sys.exit("PDF validation failed: no pages found.")
    for page in pages:
        width, height = float(page.attrib["width"]), float(page.attrib["height"])
        for char in page.iter("char"):
            quad = [float(value) for value in char.attrib["quad"].split()]
            if (min(quad[0::2]) < 35 or max(quad[0::2]) > width - 35 or
                    min(quad[1::2]) < 35 or max(quad[1::2]) > height - 35):
                sys.exit("PDF validation failed: text crosses the half-inch margin (1pt tolerance).")
    return len(pages)


OUTPUT.mkdir(parents=True, exist_ok=True)
source_hash = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
export = OUTPUT / "CSVRows.export.dfy"
pdf = OUTPUT / "CSVRows.pdf"
tex = OUTPUT / "CSVRows.tex"
tex.write_text(r"""\documentclass{article}
\usepackage[a4paper,margin=0.5in]{geometry}
\usepackage[T1]{fontenc}
\usepackage{textcomp}
\usepackage{listings}
\pagestyle{empty}
\lstset{
  language={},
  basicstyle=\ttfamily\fontsize{9}{11}\selectfont,
  columns=fullflexible,
  keepspaces=true,
  showstringspaces=false,
  showspaces=false,
  showtabs=false,
  upquote=true,
  breaklines=true,
  breakatwhitespace=false,
  breakindent=1em,
  aboveskip=0pt,
  belowskip=0pt,
  tabsize=2
}
\begin{document}
\lstinputlisting{CSVRows.export.dfy}
\end{document}
""")

commands = [
    ("source-verification", ROOT, [DAFNY, "verify", "--solver-path", str(Z3),
        "--print", str(export), "--print-mode", "Everything", str(SOURCE.relative_to(ROOT))]),
    ("export-verification", ROOT, [DAFNY, "verify", "--solver-path", str(Z3), str(export)]),
    ("typeset", OUTPUT, ["pdflatex", "-no-shell-escape", "-halt-on-error",
        "-interaction=nonstopmode", tex.name]),
    ("extract-text", OUTPUT, ["mutool", "draw", "-q", "-F", "txt",
        "-o", "CSVRows.txt", pdf.name]),
    ("extract-layout", OUTPUT, ["mutool", "draw", "-q", "-F", "stext",
        "-o", "CSVRows.layout.xml", pdf.name]),
    ("render-pages", OUTPUT, ["mutool", "draw", "-q", "-r", "100",
        "-o", "CSVRows-page-%d.png", pdf.name]),
]
report = {"date_utc": datetime.now(timezone.utc).isoformat(), "runs": []}
for name, cwd, command in commands:
    report["runs"].append(run_logged(name, cwd, command))

if "".join(export.read_text().split()) != "".join((OUTPUT / "CSVRows.txt").read_text().split()):
    sys.exit("PDF validation failed: extracted text differs from the exported program.")
if "Overfull" in (OUTPUT / "CSVRows.log").read_text():
    sys.exit("PDF validation failed: LaTeX reported overflowing content.")

page_count = validate_layout(OUTPUT / "CSVRows.layout.xml")

if hashlib.sha256(SOURCE.read_bytes()).hexdigest() != source_hash:
    sys.exit("PDF validation failed: source changed during generation; rerun the script.")
report.update({
    "source_sha256": source_hash,
    "export_sha256": hashlib.sha256(export.read_bytes()).hexdigest(),
    "pdf_sha256": hashlib.sha256(pdf.read_bytes()).hexdigest(),
    "renderer_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
    "page_count": page_count,
    "pdf_text_matches_export_ignoring_whitespace": True,
    "half_inch_text_margins_checked_with_one_point_tolerance": True,
})
(OUTPUT / "CSVRows.render.json").write_text(json.dumps(report, indent=2) + "\n")
print(f"Validated {page_count} pages: {pdf}")

if args.explain:
    fresh_run = run_logged("study-verification", ROOT, [sys.executable, str(HERE / "check.py")])
    evidence = ROOT / "evidence/lab-05/dafny"
    runs_path = evidence / "runs.json"
    runs = json.loads(runs_path.read_text())
    for path, expected_hash in runs["inputs_sha256"].items():
        if hashlib.sha256((ROOT / path).read_bytes()).hexdigest() != expected_hash:
            sys.exit(f"Report validation failed: input hash differs for {path}")
    if runs["inputs_sha256"][str(SOURCE.relative_to(ROOT))] != source_hash:
        sys.exit("Report validation failed: source changed between export and study verification.")

    metadata = [f"Run date (UTC): {runs['date_utc']}", f"Dafny: {runs['dafny']}",
                f"Solver: {runs['z3']}", f"Source SHA-256: {source_hash}",
                f"Export SHA-256: {report['export_sha256']}"]
    rows = []
    raw_logs = []
    result_fragments = []
    labels = {"core": "Core", "examples": "Examples and witnesses", "drop-valid": "Drop valid (deliberate)",
              "keep-null": "Keep null (deliberate)", "pad-short": "Pad short (deliberate)"}
    all_runs = [("Source export", report["runs"][0], OUTPUT / "CSVRows.source-verification.log", 0),
                ("Exported program", report["runs"][1], OUTPUT / "CSVRows.export-verification.log", 0)]
    all_runs += [(labels[r["name"]], r, evidence / f"{r['name']}.log", r["expected_exit"]) for r in runs["runs"]]
    for label, entry, log_path, expected_exit in all_runs:
        output = log_path.read_text()
        summary = re.search(r"Dafny program verifier finished with (\d+) verified, (\d+) errors?", output)
        actual_exit = entry.get("actual_exit", entry.get("exit"))
        if summary is None or actual_exit != expected_exit or entry.get("expected_outcome_observed") is False:
            sys.exit(f"Report validation failed: unexpected verification result for {label}.")
        verified, errors = summary.groups()
        rows.append(f"{label} & {actual_exit} & {expected_exit} & {verified} & {errors} " + r"\\")
        metadata.extend(["", f"{label} command:", shlex.join(entry["command"])])
        raw_name = f"CSVRows.result-{len(raw_logs)}.txt"
        (OUTPUT / raw_name).write_text(output)
        raw_logs.append(r"\subsection*{" + label + "}\n" + r"\lstinputlisting{" + raw_name + "}\n")
        result_fragments.append("".join(output.split()))

    (OUTPUT / "CSVRows.run-metadata.txt").write_text("\n".join(metadata) + "\n")
    results_text = r"""\section*{Recorded verification results}
The values below are generated from this run's logs. Counts are Dafny's
verification summaries, not counts of all individual assertions.
\begin{center}
\begin{tabular}{lrrrr}
Run & Actual exit & Expected exit & Verified & Errors \\
\hline
""" + "\n".join(rows) + r"""
\end{tabular}
\end{center}
Exit 4 and one verification error are expected for each deliberate mutation.
The separately verified witness lemma establishes concrete violations of the
unchanged contract; failed verification alone would not establish a defect.
\subsection*{Run identity and exact commands}
\lstinputlisting{CSVRows.run-metadata.txt}
\clearpage
\section*{Original verifier output}
""" + "\n".join(raw_logs)
    (OUTPUT / "CSVRows.results.tex").write_text(results_text)
    notes = HERE / "CSVRows-notes.tex"
    (OUTPUT / notes.name).write_bytes(notes.read_bytes())
    explained_tex = tex.read_text().replace(r"\begin{document}",
        "\\usepackage{lmodern,amsmath,amssymb}\n\\input{glyphtounicode}\n\\pdfgentounicode=1\n" + r"\begin{document}", 1).replace(
        r"\end{document}", r"\clearpage\input{CSVRows-notes.tex}\clearpage\input{CSVRows.results.tex}\end{document}", 1)
    (OUTPUT / "CSVRows-explained.tex").write_text(explained_tex)
    explained_commands = [
        ("explained-typeset", ["pdflatex", "-no-shell-escape", "-halt-on-error", "-interaction=nonstopmode", "CSVRows-explained.tex"]),
        ("explained-code-text", ["mutool", "draw", "-q", "-F", "txt", "-o", "CSVRows-explained.code.txt", "CSVRows-explained.pdf", f"1-{page_count}"]),
        ("explained-full-text", ["mutool", "draw", "-q", "-F", "txt", "-o", "CSVRows-explained.txt", "CSVRows-explained.pdf"]),
        ("explained-layout", ["mutool", "draw", "-q", "-F", "stext", "-o", "CSVRows-explained.layout.xml", "CSVRows-explained.pdf"]),
        ("explained-pages", ["mutool", "draw", "-q", "-r", "100", "-o", "CSVRows-explained-page-%d.png", "CSVRows-explained.pdf"]),
    ]
    extra_runs = [fresh_run]
    for name, command in explained_commands:
        extra_runs.append(run_logged(name, OUTPUT, command))
    if "".join(export.read_text().split()) != "".join((OUTPUT / "CSVRows-explained.code.txt").read_text().split()):
        sys.exit("PDF validation failed: explained PDF's code differs from the export.")
    full_text = "".join((OUTPUT / "CSVRows-explained.txt").read_text().split())
    if not all(fragment in full_text for fragment in result_fragments):
        sys.exit("PDF validation failed: original verifier output is missing from the explained PDF.")
    if "Overfull" in (OUTPUT / "CSVRows-explained.log").read_text():
        sys.exit("PDF validation failed: explained document has overflowing content.")
    explained_pages = validate_layout(OUTPUT / "CSVRows-explained.layout.xml")
    explained_report = {
        "date_utc": runs["date_utc"], "runs": extra_runs, "page_count": explained_pages,
        "source_sha256": source_hash, "export_sha256": report["export_sha256"],
        "pdf_sha256": hashlib.sha256((OUTPUT / "CSVRows-explained.pdf").read_bytes()).hexdigest(),
        "renderer_sha256": report["renderer_sha256"], "notes_sha256": hashlib.sha256(notes.read_bytes()).hexdigest(),
        "study_runs_sha256": hashlib.sha256(runs_path.read_bytes()).hexdigest(),
        "code_matches_export_ignoring_whitespace": True, "original_verifier_output_present": True,
        "half_inch_text_margins_checked_with_one_point_tolerance": True,
    }
    (OUTPUT / "CSVRows-explained.render.json").write_text(json.dumps(explained_report, indent=2) + "\n")
    print(f"Validated {explained_pages} pages: {OUTPUT / 'CSVRows-explained.pdf'}")
