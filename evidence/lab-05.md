# Lab 5 evidence: parsed CSV policy model

[Study plan](../README.md) · [Setup](../docs/SETUP.md) ·
[Contract](../labs/05-pipeline-correspondence/INPUT_CONTRACT.md) ·
[Model guide and commands](../labs/05-pipeline-correspondence/tla/README.md)

## Identity and scope

- Evidence date: 2026-12-20.
- Base Git revision: `10c6641432fbae2757bbc56d776927adcfa58199`. The new model and documentation are
  working-tree additions/changes; no new commit is claimed.
- Model: [CSVRows.tla](../labs/05-pipeline-correspondence/tla/CSVRows.tla).
- Model SHA-256: `691471925c458a9af49ea868ab6ff4c8520e706f8036395f1ca59412e3dffde1`.
- Method: explicit-state TLC model checking and manual counterexample review.
- Approval: the user approved the CSV model scope and validation plan after
  directing the sequence TLA+/TLC → Dafny → implementation and automated tests.

This iteration concerns a single file's already parsed header and cell values.
It checks exact eligible-record selection, column mapping, file provenance,
extraction multiplicity, header disposition, and terminal results. It does not
implement a tokenizer, a CSV application, or a distributed pipeline.

## Requirements and assumptions

The [contract](../labs/05-pipeline-correspondence/INPUT_CONTRACT.md) supersedes the
initial exact-line capstone rule. Records are mapped by column name; strings
remain strings, unquoted empty fields become null, quoted empty strings remain
empty strings, all-null/blank data records emit nothing, and wrong-width records
are rejected individually with later records still eligible. Extraction retains
duplicate accepted occurrences. Bronze deduplication is a subsequent operation.

Trusted boundary: bytes have already been decoded and tokenized into fields
with correct quoting, multiline boundaries, and null interpretation. The model
does not verify this boundary. Invalid UTF-8, NUL, and malformed CSV are excluded
from the parsed-input domain and require separate implementation evidence.

Constant assumptions require a nonempty configured input set, a distinct
non-string null marker, and a declared mutation mode. They do not assume headers
or data records are valid, nor do they assume the safety results being checked.

Safety uses `Spec` without fairness. Completion uses `FairSpec`, which adds weak
fairness of `Next`. This local sequential model has one enabled processing action
per nonterminal state. Terminal error rejection counts as termination of file
handling; it is not a claim that an invalid file was successfully ingested.
No external recovery, communication, or availability assumptions are modeled.

## Actual environment and runs

- TLC: `2026.12.15.015602`, revision `5e4bb0c`.
- JAR: `.tools/tla2tools.jar`.
- JAR SHA-256: `23fd7a13617b05a86f2ed3de0d86776968fa1f4096bbff2f5db98190728d091d`.
- Java:

```text
openjdk version "25.0.5.1" 2026-11-17
OpenJDK Runtime Environment (build 25.0.5.1+2-1-26.04.1-Ubuntu)
OpenJDK 64-Bit Server VM (build 25.0.5.1+2-1-26.04.1-Ubuntu, mixed mode, sharing)
```

Each run used one TLC worker and a 512 MiB Java heap. Exact commands, source/JAR/
configuration hashes, and actual exits are in the matching JSON manifests under
`evidence/lab-05/tlc/`. Full original output is in the linked logs below. The
model guide supplies a portable command from the repository root; its optional
trace-exploration suppression flag was used for targets and negative runs, while
the first bounded safety/completion runs used TLC's default for that flag.

| Configuration / output | Actual exit | Distinct states | Outcome |
| --- | ---: | ---: | --- |
| [safety](lab-05/tlc/safety.log) | 0 | 176892 | Successful finite check |
| [completion](lab-05/tlc/completion.log) | 0 | 176892 | Successful finite check |
| [targets](lab-05/tlc/targets.log) | 0 | 42 | Successful finite check |
| [drop-valid](lab-05/tlc/drop-valid.log) | 12 | 3 | Validated model violation |
| [keep-null](lab-05/tlc/keep-null.log) | 12 | 3 | Validated model violation |
| [pad-short](lab-05/tlc/pad-short.log) | 12 | 3 | Validated model violation |
| [unfair-completion](lab-05/tlc/unfair-completion.log) | 13 | 4 | Validated non-completion trace |

Both bounded runs finished with 245,814 generated states, 176,892 distinct states,
and zero states left on the queue. Each had 68,922 distinct initial cases. The
named supplements finished with 52 generated states and 42 distinct states.
There were no timeouts or tool failures in these seven recorded runs.

## Bounds and coverage

The exhaustive product contains two file versions, all 21 headers of length 0–2
from `{"a", "b", "", Null}`, and all 1,641 sequences of 0–2 records whose 0–3
fields come from `{Null, "", "x"}`. Thus `2 × 21 × 1641 = 68,922` initial cases.
Malformed headers are included rather than assumed away. This is exhaustive
within that product, not exhaustive over CSV files or arbitrary input sizes.

The ten named supplements include another bucket/key, whitespace, leading zeros,
literal `"null"`, commas, quotes, embedded LF/CRLF, header order, null versus empty
string, duplicate rows, invalid headers, header-only input, and a short record
between two valid records. The latter has three data records. The larger string
alphabet and three-record length are exercised by named examples only.

| Agreed behavior | Evidence in this model |
| --- | --- |
| Header required, names nonempty and unique | Bounded invalid headers terminate rejected with no output; `TerminalResult`. |
| Skip blank/all-null records; retain empty strings | `SelectedExactly` over all bounded cases, null/empty target, keep-null counterexample. |
| Reject wrong widths and continue | Short/long bounded records, valid–short–valid target, padding counterexample. |
| Preserve all eligible occurrences, including duplicates | Prefix origin equality; repeated-row target; drop-valid counterexample. |
| Exact column mapping and file provenance | `MappedExactly` against source positions and identities, without calling the mapping operator. |
| Preserve opaque string values | Bounded cells and named whitespace, leading-zero, comma, quote, and multiline values after tokenization. |
| Terminate with a result or explicit header rejection | `Finished` under fairness; no-fairness counterexample. |

No symmetry reductions, state constraints, action constraints, or random simulation
were used. As with ordinary TLC runs, fingerprint-based state storage is trusted;
the tool's collision estimates appear in the successful-run logs.

## Negative evidence, with the reference contract unchanged

Each mutation changes only the processing decision via a configuration constant.
The reference selection and mapping requirements are unchanged.

- **Drop valid:** header `a`, input row `["x"]`. Processing advances past that row
  without emitting it. `origins` is empty instead of `[1]`; a required occurrence
  is missing. TLC reports `SelectedExactly` violated.
- **Keep null:** header `a`, input row `[Null]`. The mutation emits `{"a": null}`
  although the accepted policy skips the record. TLC reports `SelectedExactly`
  violated with `origins = [1]` instead of an empty sequence.
- **Pad short:** header `a,b`, input row `["x"]`. The mutation emits
  `{"a": "x", "b": null}` rather than rejecting the wrong-width record. TLC
  reports `SelectedExactly` violated.
- **No fairness:** the correct policy emits the valid record but can then stutter
  in `Rows` forever before executing `Finish`. Safety holds, while `Finished`
  fails. This validates the need to state the scheduling assumption; it is not
  a counterexample to the fair specification.

These are validated violations of deliberately faulty model variants and an
unfair temporal specification, not observed defects in an implemented pipeline.

## Structural measures and qualitative review

Before this slice: zero repository TLA+ files/operators/processing actions for
this model. After: one TLA+ file with 28 explicit operator definitions, five state
variables, three processing actions, and a terminal stuttering transition. The
operator count includes finite case definitions, reference predicates, and
specifications; it is a structural count, not a cognitive-complexity score.
No numeric threshold or new measurement tool was introduced.

The three actions follow distinct policy stages. Header validation and object
mapping are distinct domain operations. The recursive reference and source-origin
bookkeeping let the checker compare the transition behavior to a specification
without calling its emission decision or object mapping. Mutation modes are
explicit negative-check controls rather than production behavior.

## Supported claim and limitations

For the recorded finite cases, TLC found no safety violations in the correct
policy and established terminal handling under weak fairness. It rejected the
three deliberately faulty policies and found non-completion without fairness.

Not established: arbitrary-size correctness, CSV byte parsing, null conversion
by an actual parser, diagnostics, persistent rejection/file-processing records,
JSONB equality or uniqueness, crash recovery, or S3/Kafka/PostgreSQL integration.
The selected prefixes are tracked in source order to check extraction
multiplicity; this does not require ordering of eventual database rows.

## Completion review and next stage

The approved first formal-model slice has recorded checks, runnable configurations,
counterexamples, and declared bounds. Learner review of the contract, model, and
claims is pending. Full Lab 5 completion is not claimed.

The subsequently approved Dafny stage now has its own
[proof evidence](lab-05-dafny.md) and [guide](../labs/05-pipeline-correspondence/dafny/README.md).
It does not change the finite TLC results recorded here. Next: separately plan
the actual CSV implementation and automated tests of its tokenizer and
correspondence boundaries. No Python pipeline implementation or automated
implementation test suite was added in either formal stage.
