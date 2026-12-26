# CSV record-policy model

[Lab guide](../README.md) · [Input contract](../INPUT_CONTRACT.md) ·
[Recorded evidence](../../../evidence/lab-05.md)

## What is checked

[`CSVRows.tla`](CSVRows.tla) models sequential handling of already parsed CSV
records. It has three processing actions: validate the header, process one data
record, and finish. Terminal states can stutter so that normal termination is
not reported as a deadlock. Invalid headers terminate in `RejectedHeader`;
valid inputs terminate in `Done`. Error termination does not mean successful
ingestion.

`source` contains a file identity, header, and data-record sequence. Strings and
the model value `Null` represent parsed cells. Empty string and `Null` are
different. The model assumes `Null` is not a string, a nonempty configured input
set, and one of the declared mutation modes. It does not assume valid headers,
matching widths, non-null records, or successful processing.

`output` contains extraction envelopes, each with `file` and `payload` fields.
The payload is a TLA+ function from column names to cell values, representing a
JSON-compatible object. It is not an actual PostgreSQL JSONB value.

`origins` is specification-only bookkeeping: one input position per emitted
record. It distinguishes two equal source records and lets us check that both
survive extraction. Positions are not part of the bronze deduplication key and
are not a requirement to add metadata to the future implementation.

| Property | Meaning |
| --- | --- |
| `TypeOK` | The input, phase, cursor, and origin positions stay within their domains; output and origin lengths agree. |
| `SelectedExactly` | Emitted source positions equal the eligible positions in the processed prefix, preserving multiplicity. |
| `MappedExactly` | Every emitted object has exactly the header keys, original cell values, and original file identity. |
| `TerminalResult` | Valid headers finish successfully with all eligible occurrences; invalid headers finish rejected with no output. |
| `Finished` | Eventually a terminal state is reached, including explicit header rejection. |

The selection oracle `ExpectedPositions` is a separate recursive specification;
it does not call the action's `ShouldEmit` decision. The mapping invariant checks
each header position directly instead of calling `MakePayload`. Mutations affect
the processing decision while keeping these expectations unchanged.

`Spec` includes stuttering and has no progress assumption. `FairSpec` adds
`WF_vars(Next)`: a continuously enabled non-stuttering processing step must
eventually execute. Only one processing action is enabled in each nonterminal
state, so this fairness assumption suffices here. There are no modeled service
outages, communications, or crashes in this slice.

## Configurations and finite domains

| Configuration | Domain / behavior | Expected TLC exit |
| --- | --- | ---: |
| [safety.cfg](safety.cfg) | Bounded product, correct policy; safety only | 0 |
| [completion.cfg](completion.cfg) | Same product; safety and `Finished` under fairness | 0 |
| [targets.cfg](targets.cfg) | Ten named supplements; safety and fair completion | 0 |
| [drop-valid.cfg](drop-valid.cfg) | One non-null, correctly sized record deliberately dropped | 12 |
| [keep-null.cfg](keep-null.cfg) | An all-null record deliberately emitted | 12 |
| [pad-short.cfg](pad-short.cfg) | A short record deliberately padded and emitted | 12 |
| [unfair-completion.cfg](unfair-completion.cfg) | Correct policy without fairness; checks `Finished` | 13 |

The bounded product includes **all 68,922 combinations** of:

- Two source identities: the same bucket/key at versions v1 and v2.
- Headers of length 0–2 over `{"a", "b", "", Null}`: 21 possibilities.
- Data records of length 0–3 over `{Null, "", "x"}`: 40 possibilities.
- Input sequences of 0–2 such records: 1,641 possibilities.

The source identity is fixed throughout each behavior; different files are
separate initial cases, not concurrent file ingestion. Named supplements add
another bucket/key, whitespace, leading zeros, literal `"null"`, commas, quotes,
and embedded LF/CRLF values. One named case has three data records to check a
short record between two accepted records. These supplements are individual
cases, not an exhaustive product over the larger alphabet or three-record bound.
Quoted syntax itself has already been consumed by the trusted tokenizer.

The finite domains are exploration bounds, not production input limits or a
proof for arbitrary strings, field counts, or record counts. No symmetry
reduction, state constraints, action constraints, or sampling are configured.

## Reproduce a check

From the repository root, with Java available and the downloaded tools JAR at
`.tools/tla2tools.jar`:

```bash
case_name=safety
mkdir -p ".artifacts/lab-05/tlc/$case_name"
java -Xmx512m -XX:+UseParallelGC -jar .tools/tla2tools.jar \
  -workers 1 -noGenerateSpecTE \
  -metadir ".artifacts/lab-05/tlc/$case_name" \
  -config "labs/05-pipeline-correspondence/tla/$case_name.cfg" \
  labs/05-pipeline-correspondence/tla/CSVRows.tla
```

Repeat with each configuration name from the table, excluding `.cfg`. A 12 or
13 exit is expected for the corresponding negative check; inspect the property
and trace rather than treating any nonzero exit as the expected result. A tool
error or timeout is not a passing negative check. The deliberate mutations
violate `SelectedExactly`; the unfair run violates `Finished` while safety holds.

Commands above keep disposable state under `.artifacts/` and suppress generated
trace-exploration specifications. The text counterexample remains in TLC's
output. Selected original logs and exact command/hash manifests are tracked
under `evidence/lab-05/tlc/`; rerun output can remain disposable.

## How to review the result

First inspect the contract and the reference predicates. Then inspect the
transition relation, constant assumptions, configured bounds, and enabled
properties. Check the negative traces against the accepted requirements. A
successful run supports the stated finite model only; it does not verify the
CSV tokenizer, an arbitrary-size algorithm, or the actual pipeline.

The proof obligations have the same structure as the earlier loop exercise:

1. Initially, no records have been examined and both the expected positions
   and emitted sequences are empty.
2. Header validation either enters record processing with a valid header or
   terminates with no output. During processing, the selection predicate decides
   whether to append this occurrence; the independent reference checks that
   decision. The mapping property checks values and provenance directly.
3. The cursor advances even when a record is skipped or rejected. At successful
   termination it is one past the final record, so prefix correctness covers
   the entire input. Duplicate accepted records have separate origin positions.
4. A candidate progress rank is `Len(rows) + 2` in `Header`,
   `Len(rows) - cursor + 2` in `Rows`, and zero in terminal states. Every
   processing action decreases it. Fairness rules out stuttering forever before
   executing an enabled step. This explains the termination argument; the TLC
   results remain finite checks. The subsequent
   [Dafny proof](../dafny/README.md) establishes sequential termination for
   arbitrary finite parsed inputs under Dafny's execution semantics.

All source and configuration files are committed-source candidates; the JAR is
an ignored local tool. Its exact hash and reported version are recorded with
the evidence. The [Dafny stage](../dafny/README.md) has separate evidence;
automated Python implementation tests remain a subsequent stage.
