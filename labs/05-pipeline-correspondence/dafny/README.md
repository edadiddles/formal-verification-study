# Parsed CSV policy: Dafny proof

[Lab 5](../README.md) · [Contract](../INPUT_CONTRACT.md) ·
[TLA+ stage](../tla/README.md) · [Recorded results](../../../evidence/lab-05-dafny.md)

This stage proves a sequential extraction algorithm over already parsed cells.
The contract accepts arbitrary finite inputs, including invalid headers and
wrong-width records. No fixed input bound is imposed. Byte parsing and the
Python implementation remain separate work.

## Read the proof

Open [CSVRows.dfy](CSVRows.dfy) in this order:

1. **Datatypes.** `Cell` separates `Null` from `Text("")`. `FileId` carries bucket,
   object key, and version. A `Record` contains that identity and a map. `Result`
   distinguishes a rejected header from a successfully handled file, including
   a file that emits no records.
2. **Input policy.** `HeaderValid` requires nonempty, unique string names.
   `HasNonNull` is the algorithm's selection helper. Data values are opaque
   strings/nulls: the algorithm never trims, parses numbers, or normalizes them.
3. **Independent reference.** `ExpectedPositions(header, rows, n)` recursively
   specifies exactly which positions in `rows[..n]` qualify. It spells out the
   policy rather than calling `HasNonNull` or `Extract`. `HeaderKeys` specifies
   the expected map domain.
4. **Postcondition.** `CorrectRecord` requires exactly the header keys, unchanged
   values, and unchanged identity. `ValidResult` requires header rejection or
   exactly the selected occurrences in source order, with every record mapped
   correctly. It preserves repeated eligible occurrences rather than deduplicating.
5. **Mapping loop.** `BuildPayload` constructs the map column by column. Its
   invariants cover both the processed key set and each processed value.
   Unique header names prevent later assignments from overwriting earlier values.
   Slice assertions expose the recursive `HeaderKeys` step to the solver.
6. **Extraction loop.** `Extract` rejects bad headers, then visits every data
   record. At cursor `i`, `origins` must equal the eligible positions in
   `rows[..i]`; output and origin lengths agree; every output refers to a
   correctly mapped earlier source record. Skipping advances `i`; accepting also
   appends one output and origin. At exit `i == |rows|`, giving the postcondition.
7. **Termination.** The mapping and extraction loops decrease `|header| - j` and
   `|rows| - i`. The recursive reference functions also decrease finite lengths.
   This proves sequential termination under Dafny's execution semantics; it
   makes no scheduling or distributed availability guarantee.

`origins` is ghost proof bookkeeping. Dafny erases it from compiled code; it
does not prescribe a Python API or an extra database column. The type of maps
models column-name equality, not PostgreSQL JSONB behavior.

The mapper has a specified null fallback for missing positions, matching TLA+
`MakePayload`. The correct algorithm's exact-width guard makes that fallback
unreachable for emitted rows. Keeping it explicit lets the pad-short mutation
produce a forbidden result rather than merely violate a mapper precondition.

## Correspondence with TLA+

| TLA+ concept | Dafny counterpart |
| --- | --- |
| `Null`, string cells | `Null`, `Text(string)` |
| `source.file`, `source.header`, `source.rows` | Immutable method arguments |
| `HeaderValid` | `HeaderValid` |
| Correct-mode `ShouldEmit` | Width guard and `HasNonNull` |
| `MakePayload`, `MappedExactly` | `BuildPayload`, `CorrectRecord` |
| `ExpectedPositions(cursor - 1)` | `ExpectedPositions(header, rows, i)` |
| One-based `cursor` and origins | Zero-based `i` and origins; `cursor = i + 1` |
| `ValidateHeader`, `ProcessRow`, `Finish` | Initial branch, loop body, return |
| `RejectedHeader`, `Done` | `RejectedHeader`, `Accepted(records)` |

An emitted TLA+ origin `p` corresponds to Dafny origin `p - 1`. A TLA+ `ProcessRow`
action abstracts one whole Dafny loop iteration, including the completed map
construction. The model does not expose the mapper's internal assignments.
This is a reviewed correspondence, **not a machine-checked refinement proof**.
TLC's finite temporal results and Dafny's symbolic sequential proof have
different scopes and trusted toolchains.

## Reproduce

From the repository root, with Dafny available in the shell:

```bash
python3 labs/05-pipeline-correspondence/dafny/check.py
```

If your tools are initialized in `.bashrc`:

```bash
bash -ic 'python3 labs/05-pipeline-correspondence/dafny/check.py'
```

The standard-library-only harness defaults to `.tools/z3-4.12.1-x64-glibc-2.35/bin/z3`.
Set environment variable `Z3` to another solver path or `DAFNY` to another Dafny
executable. Use a solver supported by that Dafny release. No installation occurs.

The harness verifies the core and [examples](Examples.dfy), generates three
faulty copies under `.artifacts/lab-05/dafny/`, and verifies those copies. The
[mutation definitions](mutations.json) replace only one algorithm guard. The
reference contract and loop invariants remain unchanged. Successful harness exit
means correct proofs passed and all three faulty copies failed with verification
exit 4 and a loop-invariant diagnostic. Unexpected failures and timeouts fail
the harness. Logs and a manifest are written to `evidence/lab-05/dafny/`;
rerunning replaces those records.

For the core alone:

```bash
dafny verify --solver-path "$PWD/.tools/z3-4.12.1-x64-glibc-2.35/bin/z3" \
  labs/05-pipeline-correspondence/dafny/CSVRows.dfy
```

The examples assert concrete results for invalid headers, header-only input,
filtering, continued processing after rejected rows, repeated occurrences,
opaque string values, and arbitrary file identity. Intermediate assertions are
proved solver hints, not assumptions. `MutationWitnesses` separately proves
that three concrete bad outcomes violate `ValidResult`. A failed generic proof
alone would not establish an actual violation.

No `assume`, axioms, verification disabling, or nontermination allowances are
used. No Python extraction tests or compiled Dafny execution are claimed here.
The proof trusts Dafny, its translation, Z3, and the written specification.

## Generate a PDF of Dafny's output

From the repository root:

```bash
bash -ic 'python3 labs/05-pipeline-correspondence/dafny/render.py'
```

The [renderer](render.py) uses Dafny's `--print` with `--print-mode Everything`
while verifying `CSVRows.dfy`. It also verifies the exported program, then passes
the exported file directly to LaTeX's `\lstinputlisting`. By default the PDF contains only
that program listing, with 0.5-inch margins, automatic line wrapping, and no
added mathematical interpretation. Dafny's printer controls declaration order
and formatting and omits the original source comments. It preserves the code,
contracts, ghost declarations, invariants, assertions, and lemmas present in
the exported program. The original `.dfy` file is unchanged.

Output files are under `.artifacts/lab-05/dafny/`:

- [CSVRows.pdf](../../../.artifacts/lab-05/dafny/CSVRows.pdf): the generated PDF.
- `CSVRows.export.dfy`: Dafny's unedited parsed-program output.
- `CSVRows.render.json`: commands, actual exits, hashes, page count, and checks.
- `CSVRows.*.log`: verification, typesetting, and rendering logs.
- `CSVRows-page-*.png`: rendered pages for visual review.

The renderer requires Dafny, the supported Z3 solver, `pdflatex`, and `mutool`.
LaTeX packages `geometry`, `listings`, `fontenc`, and `textcomp` must be installed.
The `DAFNY` and `Z3` environment overrides work as in the verification harness.
No packages are installed by the script. Generated files remain ignored by Git.

Generation fails if verification/typesetting/rendering fails, extracted PDF text
differs from the exported program after whitespace normalization, LaTeX reports
overflow, or any text crosses the half-inch margin (with a one-point tolerance
for glyph bounds). Each external command has a 120-second limit; unexpected
errors remain visible. Reruns overwrite generated outputs and logs. PDF metadata
can change between runs; compare source/export hashes for program content.

For the expanded document, including mathematical explanations and fresh run
results:

```bash
bash -ic 'python3 labs/05-pipeline-correspondence/dafny/render.py --explain'
```

This also produces
[CSVRows-explained.pdf](../../../.artifacts/lab-05/dafny/CSVRows-explained.pdf):

1. The complete Dafny export, included without edits.
2. [Authored mathematical commentary](CSVRows-notes.tex) covering eligibility,
   exact selection/mapping, loop initialization/preservation/exit, and termination.
3. A generated results table, run date, tool versions, hashes, exact commands,
   and original verifier output for the source, export, examples, and mutations.

The expanded mode reruns `check.py`; its five study results must match their
expected exits. The renderer checks input hashes before building the report,
extracts counts from the actual logs, and checks that every original verifier
log appears in the PDF after whitespace normalization. The code pages must
still match the exported program. Both documents receive the same margin and
overflow checks; the commentary is reviewed as exposition, not a separately
machine-checked proof. The existing proof source and expectations are unchanged.

The additional LaTeX packages `lmodern`, `amsmath`, and `amssymb`, plus
`glyphtounicode.tex`, must be available. Latin Modern vector fonts and Unicode
mapping support readable equations and reliable text extraction. These were
already installed in the study environment. The expanded manifest, page images,
and logs use the `CSVRows-explained` prefix in the same artifact directory.
