# Lab 5 evidence: parsed CSV Dafny proof

[Study plan](../README.md) · [Contract](../labs/05-pipeline-correspondence/INPUT_CONTRACT.md) ·
[Proof guide](../labs/05-pipeline-correspondence/dafny/README.md) · [Earlier TLC evidence](lab-05.md)

## Identity and scope

Recorded run: 2026-12-26 UTC (2026-12-25 America/New_York). The user approved
this Dafny specification, sequential algorithm, concrete examples, three faulty
variants, and evidence stage. These are working-tree additions; no commit is
claimed. No application implementation or dependency was added.

Source: [CSVRows.dfy](../labs/05-pipeline-correspondence/dafny/CSVRows.dfy).
SHA-256: `7245e6b87b63a439efcae0054446e49a54661a0452fca7eb4866caea1f762afb`.

The postcondition specifies header rejection or the exact sequence of eligible,
correctly mapped parsed records, preserving file identity and multiplicity.
`Extract` has no input preconditions. Headers and record sequences may have
arbitrary finite lengths; invalid headers and malformed record widths are
included in the domain. `BuildPayload` requires a valid header, established by
the caller. Its null fallback is unreachable for rows emitted by correct
`Extract`, whose guard requires exact width.

## Actual verification

- Dafny: `4.11.0+fcb2042d6d043a2634f0854338c08feeaaaf4ae2`.
- Z3: `4.12.1`, 64 bit, explicitly supplied using `--solver-path`.
- Command from the repository root:

  ```bash
  bash -ic 'python3 labs/05-pipeline-correspondence/dafny/check.py'
  ```

- Harness exit: **0**. All five runs produced the expected outcome.
- [Manifest](lab-05/dafny/runs.json): exact commands, versions, input hashes,
  generated mutation hashes, and expected/actual exits.
- Logs are original final verifier output. Earlier development attempts needed
  slice, index, and map-equality proof hints; those attempts are not represented
  as passing runs. Expected example results and the policy contract were retained.

| Run | Actual exit | Verifier summary | Interpretation |
| --- | ---: | --- | --- |
| [Core](lab-05/dafny/core.log) | 0 | 9 verified, 0 errors | Core declarations and methods verified |
| [Examples](lab-05/dafny/examples.log) | 0 | 5 verified, 0 errors | Four example methods and one witness lemma verified |
| [Drop valid](lab-05/dafny/drop-valid.log) | 4 | 8 verified, 1 error | Unchanged selection loop invariant fails |
| [Keep null](lab-05/dafny/keep-null.log) | 4 | 8 verified, 1 error | Unchanged selection loop invariant fails |
| [Pad short](lab-05/dafny/pad-short.log) | 4 | 8 verified, 1 error | Unchanged selection loop invariant fails |

No warnings, timeouts, or tool-launch errors occurred in these final runs.
The examples import the core contracts; the separate core run verifies their
implementations. The reported verifier counts are tool summaries, not counts
of all individual assertions or mathematical theorems.

## Requirements and evidence

| Requirement | Symbolic obligation and concrete examples |
| --- | --- |
| Require nonempty, unique, non-null string header names | `HeaderValid`, rejected branch of `ValidResult`; `InvalidHeaders` checks absent, null, empty-string, duplicate names. |
| Accept a header-only file with zero output | `ValidResult` with empty expected positions; `HeaderOnly`. |
| Skip blank/all-null records; preserve quoted empty strings | Exact `ExpectedPositions` equality; `FilteringAndMultiplicity` includes empty record, all-null row, empty-string row. |
| Reject short/long records and continue | Width condition in independent reference; valid–short–blank–null–long–valid sequence in `FilteringAndMultiplicity`. |
| Preserve duplicates during extraction | Origin sequence equality and output length; repeated input maps to repeated output in `FilteringAndMultiplicity`. |
| Preserve header names and all string/null values | `CorrectRecord` requires exact keys and values; `ValuesAndProvenance` covers whitespace/case in names, spaces, numeric-looking text, literal null, comma, quote, LF, CRLF, and null. |
| Preserve bucket/key/version | `CorrectRecord.file == file`; `ValuesAndProvenance` proves its example for any `FileId`, not one fixed identity. |
| Terminate for finite input | Both loops have nonnegative decreasing lengths; both recursive reference functions decrease their finite argument. |

Examples use parsed values. They do not test that CSV quoting produces those
values, that a tokenizer selects the first nonblank header, or that a particular
database serializer preserves them.

## Deliberately faulty variants

[Mutation definitions](../labs/05-pipeline-correspondence/dafny/mutations.json)
change exactly one algorithm guard per copy. The harness requires one occurrence
of the original guard before replacement. Reference predicates, method
postconditions, mapping code, and loop invariants remain unchanged.

The generic proof failures alone would be insufficient to establish bugs.
The separately verified `MutationWitnesses` lemma proves these concrete outcomes
violate `ValidResult`; inspection of the changed guards establishes that each
faulty algorithm would produce the corresponding outcome:

| Mutation | Input | Forbidden result |
| --- | --- | --- |
| Drop valid | Header `a`, row `["x"]` | No output/origins rather than one eligible occurrence. |
| Keep null | Header `a`, row `[Null]` | Emits `{"a": Null}` at origin 0 rather than skipping it. |
| Pad short | Header `a,b`, row `["x"]` | Emits `{"a": "x", "b": Null}` at origin 0 rather than rejecting the wrong-width row. |

These combine failed verification with checked concrete violations of the
specification. No automatic Dafny counterexample extraction or execution of a
compiled mutant is claimed. TLC has separate finite execution counterexamples
for these policies in the earlier evidence.

## Structural measures and review

[Measured structure](lab-05/dafny/structure.json) records a zero-file pre-change
Dafny baseline and the following after state:

- Two Dafny files: six methods (two core, four examples), one witness lemma,
  six functions/predicates, two while loops, and two statement-level conditionals.
- A standard-library-only verification harness with zero function definitions,
  two loop statements, three conditional statements, and one try statement.
  The harness generates disposable variants and records commands/results.

These are direct syntax counts, not a cognitive-complexity score or a proposed
threshold. Expressions, comprehensions, and quantified formulas are not counted
as statement-level loops/conditionals. No complexity tool or dependency was
introduced. The core extraction flow stays within one method. The mapping helper
isolates the distinct column-to-map operation for its own contract and proof.

The examples contain explicit index/slice/map facts to help quantifier
instantiation. This is additional proof detail rather than application control
flow. It should be reviewed when changing the representation or specification;
the generic core proof is substantially shorter than the example proof hints.

## Supported claim and limitations

Under Dafny's semantics and trusted verification toolchain, the sequential
algorithm terminates and satisfies the stated parsed-row contract for arbitrary
finite inputs. No `assume` statements, axioms, disabled verification, or allowed
nontermination were added to obtain this result.

The [TLA-to-Dafny mapping](../labs/05-pipeline-correspondence/dafny/README.md)
documents one-based versus zero-based origins and the abstraction of a whole
mapping operation. It is manually reviewed correspondence, not a verified
refinement relation. The original TLC source is unchanged; its finite results
and fairness assumptions remain separate evidence.

Not established: correctness of CSV byte decoding/tokenization, an eventual
Python translation, compiled Dafny execution, JSONB semantics, bronze uniqueness,
notification delivery, Kafka offsets, database transactions, crash recovery, or
end-to-end progress. Immutable sequential values do not model storage failures
or memory exhaustion. No production security/performance claim follows from
this proof.

Next: walk through the specification and loop proof with the learner. Before
the later Python stage, settle pending BOM/resource-limit choices and approve
its implementation and testing plans. Persistent file-processing/rejection
tracking remains deferred as agreed. Full Lab 5 completion is not claimed.

## Generated program PDF

The user separately approved typesetting Dafny's own output without mathematical
interpretation. The [generation script](../labs/05-pipeline-correspondence/dafny/render.py)
exports the parsed program using `--print` and `--print-mode Everything`, verifies
the source and export, and typesets the exported file directly. It does not
change the source or rewrite the program as prose or mathematical notation.

Run on 2026-12-26 UTC (2026-12-25 America/New_York):

```bash
bash -ic 'python3 labs/05-pipeline-correspondence/dafny/render.py'
```

- Exit 0; source and exported program each report **9 verified, 0 errors**.
- [PDF](../.artifacts/lab-05/dafny/CSVRows.pdf): two A4 pages with 0.5-inch margins.
- Text extracted by MuPDF matches the exported program after whitespace
  normalization. LaTeX reports no overflows. All glyph bounds are within the
  margins with a one-point tolerance. Both rendered pages were visually reviewed.
- Source SHA-256 remains
  `7245e6b87b63a439efcae0054446e49a54661a0452fca7eb4866caea1f762afb`.
- Export SHA-256:
  `4122623541a3af35005b684046e155ee5e0a5700ab2b2344a023783f180880c9`.
- [Generation manifest](lab-05/dafny/pdf.json) records the exact commands, exits,
  PDF hash, and renderer hash for this run. Logs and page images remain alongside
  the PDF in the ignored artifact directory.
- [Renderer structure](lab-05/dafny/pdf-structure.json) records before/after syntax
  counts. The new script uses the standard library and existing external tools;
  no dependencies, proof source, or proof expectations changed.

The PDF presents Dafny's exported program. It is not a solver derivation or an
independently checkable proof certificate. Dafny's own printer changes layout,
orders declarations, and drops original source comments; the export is retained
unedited for comparison. The renderer adds only layout and line wrapping.

## Expanded PDF with mathematical commentary and run results

The user subsequently approved a second PDF retaining the export and adding
mathematical commentary and fresh verification results. Reproduce with:

```bash
bash -ic 'python3 labs/05-pipeline-correspondence/dafny/render.py --explain'
```

The final recorded run on 2026-12-26 UTC exited **0**. The
[six-page PDF](../.artifacts/lab-05/dafny/CSVRows-explained.pdf) contains the
complete exported program (pages 1–2), mathematical commentary (pages 3–4), and
generated results, exact commands, identities, and original output (pages 5–6).
The code-only PDF remains available separately.

Actual results: source/export/core each **9 verified, 0 errors**, and examples
**5 verified, 0 errors** (all exit 0). Each deliberate mutation again reports
**8 verified, 1 error**, exit 4, at the unchanged origin-selection invariant.
The harness exits 0 because all expected outcomes were observed. The table and
raw output in the PDF were checked against these logs; no proof source,
contracts, or example expectations changed.

The [commentary source](../labs/05-pipeline-correspondence/dafny/CSVRows-notes.tex)
defines the eligible-origin sequence, exact mapping requirement, mapping-loop
invariant, extraction-loop invariant, and decreasing length measures. It explains
why uniqueness prevents overwrites, why output/origin lengths must agree, and
why the cursor bounds establish full-input correctness at exit. The commentary
is authored explanation, not an additional verified theorem or solver trace.

Validation confirmed that the code pages match Dafny's export after whitespace
normalization, every original verifier log occurs in the PDF, LaTeX reports no
overflows, and all glyph bounds satisfy the 0.5-inch margins with a one-point
tolerance. All six rendered pages were visually reviewed for code, equations,
table values, wrapping, and clipping. An initial font-encoding issue in text
extraction was resolved using the already installed Latin Modern vector fonts
and Unicode mapping; the content and margin checks were retained.

The [expanded generation manifest](lab-05/dafny/pdf-explained.json) records the
source/export/PDF/renderer/commentary hashes and the fresh study-manifest hash.
The [structure comparison](lab-05/dafny/pdf-explained-structure.json) measures the
whole renderer before and after this change. Two shared helpers isolate logged
external commands and physical-margin validation for both PDFs. The additional
control flow generates and validates the optional results report; the Dafny
algorithm remains unchanged. No new dependency was installed or complexity
threshold introduced.
