# CSV input and row contract

[Lab 5](README.md) · [TLA+ model and commands](tla/README.md)

This contract records the CSV decisions agreed during the study. It supersedes
the initial exact-line interpretation for the capstone. Labs 1–4 remain
introductory models; their results do not automatically verify these CSV rules.

## Source identity and supported format

The initial format is CSV with a required header. JSON input is deferred.
A source file is identified by bucket, object key, and object version. Records
from different identities remain separate even when their payloads are equal.

CSV syntax determines logical records, including quoted commas, doubled quotes,
and multiline fields. Physical lines are not the unit of ingestion. The first
nonblank CSV record is interpreted as the header. Without a separate expected
schema, we cannot reliably detect ordinary data presented as that header.

## Header and field values

Header names must be nonempty, unique strings. Preserve their case and whitespace;
do not trim or rename columns. Missing, null, empty-string, and duplicate header
names reject the file. A header-only file is valid and emits no data records.

Cell values remain strings, with one explicit null rule:

| CSV field | Parsed value |
| --- | --- |
| `apple` or `"apple"` | `"apple"` |
| Empty unquoted field | JSON `null` |
| `""` | Empty string `""` |
| `01` | String `"01"` |
| `null` or `NULL` | The corresponding literal string |
| Spaces, tabs, or newlines within a field | Preserved as part of the string |

JSON null is distinct from an empty string and from the literal string `"null"`.
Python's standard CSV reader supports the empty-unquoted distinction through
[`QUOTE_NOTNULL`](https://docs.python.org/3.14/library/csv.html#csv.QUOTE_NOTNULL).
The TLA+ model begins after this tokenization and null conversion.

## Data-record policy

For a valid header:

1. Blank records produce no output.
2. Data records with the wrong number of fields are rejected individually;
   continue with subsequent records. Do not pad or truncate them.
3. Records whose fields are all null produce no output.
4. Map every remaining record to an object keyed by the header names. Preserve
   every string or null value and attach the unchanged source identity.

For header `name,age`:

| Record | Result |
| --- | --- |
| Blank record | Skip |
| `,` | Skip: both fields are null |
| `Alice,` | `{"name": "Alice", "age": null}` |
| `"",""` | `{"name": "", "age": ""}` |
| `Alice` | Reject this record: one field rather than two |
| `Alice,42,extra` | Reject this record: three fields rather than two |

The model checks emitted results, not diagnostic messages. A wrong-width null-only
record also emits nothing; recording rejection reasons is outside this model.
Persistent rejection reporting and file-level processing tracking are deferred.
That future tracking must support a processed file with no bronze data rows.

Invalid UTF-8, NUL characters, and parser-reported malformed CSV remain explicit
file errors in the planned implementation. They are outside this model's parsed
input domain, not cases for which TLC has verified the tokenizer's behavior.
Byte-order-mark handling and resource limits must be settled before implementation.

## Extraction and bronze have different responsibilities

Extraction preserves repeated accepted records. Two equivalent source records
produce two equivalent extraction results. It does not claim output uniqueness.

Bronze will store each row payload as JSONB. Its deduplication identity is the
file identity plus the parsed column-name-to-value mapping. Formatting-only CSV
differences do not distinguish records. Different string values, null versus
empty string, and different file identities do distinguish them. Object key
order is not part of row equivalence.

Database equality, atomic uniqueness enforcement, and the mapping from this
abstract object to actual JSONB are later verification boundaries. A hash alone
is not the agreed definition of row equivalence.

## Model boundary and acceptance claims

The current model checks header decisions, filtering, exact mapping, provenance,
and extraction multiplicity. Its safety claim is that output at each processing
prefix consists exactly of the eligible input occurrences, correctly mapped.
It also checks terminal results and termination under weak fairness.

The model receives one candidate header and a sequence of already parsed data
records. A missing header is represented by an empty header sequence. The
tokenizer is responsible for recognizing quoting, record boundaries, and leading
blank records before selecting that candidate header.

It does not model bytes, a CSV parser implementation, log delivery, S3
notifications, Kafka, PostgreSQL, retries, or crashes. Those boundaries require
subsequent models and implementation evidence. The [Dafny proof](dafny/README.md)
now covers this parsed-row policy for arbitrary finite inputs. Python
implementation and automated implementation tests follow.
