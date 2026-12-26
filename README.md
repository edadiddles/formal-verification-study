# Formal verification study

A hands-on study of using an LLM to specify, model, implement, and verify
software, culminating in a local streaming ingestion pipeline:

```text
S3-compatible storage --object-created notification--> publisher
publisher --> Kafka --> Python consumer --> PostgreSQL bronze
```

The goal is to supervise verification work: decide whether the specification
captures the intended behavior, independently run the tools, interpret failures,
and identify what the evidence actually establishes. Familiarity with programming
is assumed; prior experience with formal methods is not.

This repository contains the agreed study plan, six lab guides with LLM prompts
and worksheets, a setup guide, and an evidence template. Lab 5 now includes a
[CSV policy model with TLC configurations](labs/05-pipeline-correspondence/tla/README.md)
and [recorded TLC results](evidence/lab-05.md), plus a
[verified Dafny algorithm](labs/05-pipeline-correspondence/dafny/README.md) with
[proof evidence](evidence/lab-05-dafny.md). Python implementation, automated
implementation tests, and infrastructure remain separately approved steps.

## Start here

For independent practice after the worked examples, use the
[six specification extensions](extensions/README.md). They progress from explicit
Python-sized requirements to qualitative distributed-system requests, with less
stakeholder support and an emphasis on arguing for an implementation proposal.

Read the [setup guide](docs/SETUP.md), then work through the labs in order.
Use the [evidence template](templates/EVIDENCE.md) to record actual results in
`evidence/lab-01.md` through `evidence/lab-06.md`. Create `evidence/` when first
needed and keep records directly in it so the template's links remain valid.
The guides distinguish planned exercises from completed verification.

| Lab | Guide | Prompts | Worksheet |
| --- | --- | --- | --- |
| 1 | [Can we trust this specification?](labs/01-specifications/README.md) | [Prompts](labs/01-specifications/PROMPTS.md) | [Worksheet](labs/01-specifications/WORKSHEET.md) |
| 2 | [Can we trust this proof?](labs/02-proofs/README.md) | [Prompts](labs/02-proofs/PROMPTS.md) | [Worksheet](labs/02-proofs/WORKSHEET.md) |
| 3 | [What changes with concurrency?](labs/03-concurrency/README.md) | [Prompts](labs/03-concurrency/PROMPTS.md) | [Worksheet](labs/03-concurrency/WORKSHEET.md) |
| 4 | [What changes with failures?](labs/04-distributed-failures/README.md) | [Prompts](labs/04-distributed-failures/PROMPTS.md) | [Worksheet](labs/04-distributed-failures/WORKSHEET.md) |
| 5 | [Does the implementation match the model?](labs/05-pipeline-correspondence/README.md) | [Prompts](labs/05-pipeline-correspondence/PROMPTS.md) | [Worksheet](labs/05-pipeline-correspondence/WORKSHEET.md) |
| 6 | [Independent ETL challenge](labs/06-independent-challenge/README.md) | [Prompts](labs/06-independent-challenge/PROMPTS.md) | [Worksheet](labs/06-independent-challenge/WORKSHEET.md) |

## Time budget

Budget **30–45 hours** for the core study. This is a planning estimate, not a
completion guarantee. Optional reading and extensions are additional.

| Lab | Estimated hours |
| --- | ---: |
| 1. Can we trust this specification? | 2–3 |
| 2. Can we trust this proof? | 4–6 |
| 3. What changes with concurrency? | 3–4 |
| 4. What changes with failures? | 4–6 |
| 5. Does the implementation match the model? | 5–8 |
| 6. Independent ETL challenge | 6–10 |
| **Hands-on subtotal** | **24–37** |
| Core reading, setup, and review across the study | 6–8 |
| **Total** | **30–45** |

At five hours per week, allow roughly six to nine weeks. Tool setup, familiarity
with Kafka/PostgreSQL, and proof debugging are the largest sources of variation.
Each lab can span several sessions; setup and reading time are counted once in
the shared allowance above.

## Agreed capstone behavior

Run locally in Docker with an S3-compatible service, Kafka, a Python processing
path, and PostgreSQL as a bronze datastore. Object-created notifications trigger
publication of source records to Kafka.

The initial source format is **CSV with a required header**. Each accepted
logical record becomes a column-name-to-value object; bronze will store that
payload as JSONB with source provenance. JSON input is deferred.

- A file is identified by **bucket + object key + version**.
- Preserve non-null CSV cell values as strings, including whitespace and leading
  zeros. Empty unquoted fields become null; quoted empty strings remain strings.
- Skip blank/all-null data records. Reject wrong-width records individually and
  continue with subsequent records; do not pad or truncate them.
- Extraction preserves repeated accepted records. Bronze deduplicates by the
  file identity and parsed row equivalence, including column names and values.
- Reprocessing a successfully loaded file adds no bronze rows. Equivalent rows
  in different file identities remain separate.
- Persistent rejection reporting and file-level processing tracking, including
  files producing zero data rows, are deferred.

The [input contract](labs/05-pipeline-correspondence/INPUT_CONTRACT.md) records
header validation, the parser trust boundary, and remaining implementation
choices. These decisions supersede exact-source-line deduplication for the
capstone. Labs 1–4 retain their original introductory examples; their proofs
and model checks do not automatically establish the revised CSV behavior.

### Properties to specify and check

| Property | Required meaning |
| --- | --- |
| Correct content and provenance | Every stored payload corresponds to an accepted parsed record from the identified file; column names and string/null values are preserved. |
| Uniqueness | A file identity and equivalent parsed payload have at most one bronze row. Extraction itself preserves duplicate occurrences. |
| Independence between files | Deduplication does not merge records from different file identities. |
| Replay safety | Replaying already loaded input leaves bronze rows unchanged. |
| Eventual completeness | Every distinct eligible parsed payload reaches bronze under explicitly stated delivery, retention, recovery, and scheduling assumptions. Skipped/rejected records are excluded by the agreed contract. |

Safety properties constrain what may happen. Eventual completeness is a
progress property: absence of duplicates alone does not establish absence of
loss. A model that never processes a record can satisfy uniqueness.

### Decisions to settle before pipeline implementation

These are open design choices or proposed safeguards, not additional agreed
requirements:

- Treat inputs as completed objects rather than files being tailed while they
  change; enable versioning and read the version named by each notification.
- Choose the S3-compatible service and notification transport, including its
  durability, redelivery, and acknowledgment behavior.
- Validate the tokenizer's UTF-8, null/empty, quoting, and multiline behavior
  against the agreed CSV contract; settle byte-order-mark and resource policies.
- Define the Kafka message envelope, partitioning, and record provenance.
  Record position may aid diagnosis but is not the deduplication identity.
- Choose database equality and uniqueness enforcement matching parsed-row
  equivalence. A content hash alone introduces a collision assumption.
- Define transaction and offset-commit behavior, including safe handling of
  partial processing and consumer rebalances if those enter the scope.
- State the recoverable failure model and retention assumptions. Permanent
  storage loss and expired input cannot be hidden behind an unconditional
  completeness claim.
- Keep the initial environment local, with synthetic data and development
  credentials. Production access control, deployment, scale, and high
  availability require separate scope.

Kafka, PostgreSQL, the object store, and verification tools are trusted
components with documented assumptions. The study checks application behavior
at their boundaries; it does not verify their internals. A local single-broker
setup does not demonstrate replicated broker fault tolerance.

## Evidence and LLM working method

| Evidence | What it establishes |
| --- | --- |
| Dafny proof | Verified code satisfies its formal contract under the declared assumptions and verification settings. |
| TLC model-checking run | The configured finite model satisfies the checked properties within the completed exploration. |
| Pipeline test | The running implementation behaves as expected in the exercised scenario. |

A verified Dafny algorithm does not automatically verify a Python translation.
A successful TLC run does not prove the running pipeline implements the model.
Each connection needs an explicit argument and appropriate tests; a
machine-checked correspondence proof would be a separate undertaking.

For each lab:

1. Read the short assignment and write the intended behavior in your own words.
2. Review and approve the requirements, assumptions, and test expectations
   before asking the LLM to repair or implement anything.
3. Ask the LLM for an approach, a specification, and an explanation of its
   obligations. Keep accepted requirements fixed during repair exercises.
4. Run the actual verifier or checker independently. Feed back its real output
   and classify it using the evidence template. Distinguish a validated violation
   from an inconclusive proof attempt or tool failure; an LLM's assertion of
   success is not evidence.
5. Challenge the result with a counterexample or deliberately broken variant.
   Inspect changed assumptions, preconditions, unchecked axioms, disabled
   obligations, and model restrictions that could conceal the defect.
6. Record what the result supports, what it assumes, and what remains unverified.

Proposed changes to accepted requirements or failing-test expectations require
review. Intentionally weak specifications belong in clearly labeled exercises;
they must not silently replace the contract used to assess a repair.

## Labs

### 1. Can we trust this specification?

Begin with a tiny function to introduce preconditions and postconditions, then
ask the LLM to express the bronze contract over abstract file identities and
line text. Review a contract that checks uniqueness but permits dropped records,
one that merges different files, and an impossible precondition that excludes
all real inputs.

**Completion evidence:** explain concrete witnesses showing what the weak
contracts permit, identify a satisfiable input, and review a stronger contract
covering preservation, completeness for a completed operation, and uniqueness.
Distinguish this operation-level contract from eventual distributed progress.

### 2. Can we trust this proof?

Have the LLM implement and verify a small sequential deduplication algorithm in
Dafny against the accepted contract. Learn sequences, sets, quantifiers, loop
invariants, and termination through that example. Include empty input, repeated
lines, distinct text, and distinct file identities in the specification review.

**Completion evidence:** a real successful verification run, an explanation of
the invariant and termination argument, and verification failures for seeded
defects, with validated witnesses of the violated requirements. Classify supplied
diagnostic cases to distinguish defects from inconclusive attempts and tool
failures. Explain why strengthening assumptions or weakening the contract is
not an acceptable repair without approval.

### 3. What changes with concurrency?

Introduce TLA+ state variables and actions using two workers that separately
check for a line and insert it. Inspect the duplicate-insert trace, then model
an atomic operation enforcing the intended uniqueness boundary.

**Completion evidence:** an explained counterexample, a completed TLC run for
the corrected finite model, and an account of which implementation operation
must supply the modeled atomicity. Do not claim database correspondence yet.

### 4. What changes with failures?

Extend a small Kafka-to-PostgreSQL model with consumption, database commits,
offset commits, process crashes, restart, and replay. Examine committing an
offset before its rows are durable, and a crash after the database commits but
before Kafka records progress. Include ambiguous outcomes where an operation
can succeed even though its caller does not receive confirmation.

**Completion evidence:** lost-record counterexamples for unsafe ordering,
checked safety properties for a repaired protocol, and a separate progress
check with explicit recovery and fairness assumptions. Explain how progress
can fail if those assumptions are removed. Record finite model parameters and
any exploration restrictions.

### 5. Does the implementation match the model?

Begin with the [parsed CSV policy model](labs/05-pipeline-correspondence/tla/README.md),
then the [Dafny proof](labs/05-pipeline-correspondence/dafny/README.md), then Python implementation and automated tests. The first
TLC evidence concerns bounded parsed-record handling, with tokenization trusted.
Build the local pipeline in subsequent approved slices and extend the formal
model to notification receipt, versioned reads, partial Kafka publication, and
notification acknowledgment.

**Completion evidence:** completed safety and progress checks of the extended
finite model, with actual output, properties, bounds, restrictions, and recovery
assumptions; a mapping from model actions to concrete publisher, consumer, and
SQL operations; boundary tests for every agreed bronze property;
and an end-to-end run. Include partial publication and replay, same-file
equivalent rows, equivalent payloads in different files, and replacement versions.
Document any behavior that the model abstracts away.

### 6. Independent ETL challenge

Work with fewer hints and keep the worked solution separate. Direct an LLM to
diagnose and repair a pipeline containing undisclosed seeded defects while
preserving the accepted requirements. Use controlled failure points rather
than timing-dependent sleeps to exercise critical commit and acknowledgment
windows.

**Completion evidence:** retained requirements, an explained defect and repair,
reproducible formal checks, and failure experiments demonstrating the claimed
behavior in the implementation. Submit a limitations report separating proved,
model-checked, tested, assumed, and unverified claims. Completion also requires
an explicitly rejected unsupported verification claim with a concrete explanation
of why its evidence is insufficient.

## Reading assignments

Read the selected sections before or alongside their exercise; whole manuals
and whole books are not required. Core reading fits within the shared time
allowance. The questions below turn reading into a review task.

| Lab | Core reading | Question to bring to the exercise |
| --- | --- | --- |
| 1 | [Dafny tutorial](https://dafny.org/latest/OnlineTutorial/guide): Introduction, Methods, Pre- and Postconditions. | Can an implementation return no records and still meet this contract? |
| 2 | [Dafny tutorial](https://dafny.org/latest/OnlineTutorial/guide): Loop Invariants and Termination; [Collection Types](https://dafny.org/latest/OnlineTutorial/ValueTypes): the Sets and Sequences sections, stopping before Multisets. | What remains true after every iteration, and what decreases? |
| 3 | [Specifying Systems](https://lamport.azurewebsites.net/tla/book.html): Chapter 2, Specifying a Simple Clock; [TLC guide](https://www.docs.tlapl.us/using:tlc:start): introduction and basic invocation. | Where does one modeled action begin and end? |
| 4 | [Kafka design](https://kafka.apache.org/41/design/design/): Message Delivery Semantics; [Specifying Systems](https://lamport.azurewebsites.net/tla/book.html): Section 8.1, Temporal Formulas (stop before 8.2), and Section 8.4, Weak Fairness (stop before 8.5). Sections 8.2–8.3 and the rest of Chapter 8 are optional for this lab. | Which failures are allowed, and what must eventually happen for recovery to make progress? |
| 5 | [S3 event notifications](https://docs.aws.amazon.com/AmazonS3/latest/userguide/EventNotifications.html), [event message structure](https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html), [PostgreSQL unique indexes](https://www.postgresql.org/docs/current/indexes-unique.html), and [INSERT](https://www.postgresql.org/docs/current/sql-insert.html): ON CONFLICT. | Which documented component guarantees justify each modeled action? |
| 6 | Revisit the sections relevant to the seeded defects and proposed repairs. | Does the evidence support the claim, or only a narrower statement? |

Optional references:

- [Dafny reference](https://dafny.org/latest/DafnyRef/DafnyRef.html): consult
  `assume`, `{:axiom}`, and `{:verify false}` when auditing proof assumptions.
- [Specifying Systems](https://lamport.azurewebsites.net/tla/book.html): Chapters
  3–4 for communication examples, Chapter 7 for specification advice, and more
  of Chapter 8 for liveness. The author's page provides a downloadable copy.
- More of the Kafka design documentation for replication and retention when
  extending the failure model beyond application-process recovery.

Documentation links are study references, not selected runtime versions.
Tool and service versions will be pinned when their implementation steps are
planned and validated.

## Lab materials and completion record

Each implemented lab should include an explanation, starter material, reusable
LLM prompts, adversarial exercises, hints, a separate worked solution, and
reproducible commands. The final challenge should be attempted before opening
its solution.

Keep a concise evidence record for each completed lab:

- Reviewed requirements and assumptions, including meaningful input examples.
- Tool versions, exact commands, exit results, and relevant output.
- For TLC, configured model sizes, checked properties, and exploration outcome.
- An explained counterexample or rejected variant and why the repair works.
- Remaining limitations and a distinction between model and implementation.

Use a small set of meaningful tests. Protect every specific agreed requirement;
do not turn implementation details into requirements merely to make tests pass.
Freeze the relevant expectations before repair exercises. Later implementation
plans will select fixtures and complexity measurements before code is changed;
no numeric complexity threshold or additional analysis tool is selected yet.

## Repository hygiene

The starter `.gitignore` reserves these root directories for untracked local
material:

- `.tools/`: downloaded tool binaries and distributions.
- `.local/`: local service data and machine-specific files.
- `.artifacts/`: disposable generated code, raw logs, and checker output.

Python caches/environments, local `.env` files, and TLC `states/` directories
are also ignored. Shareable `.env.example` and `.env.template` files are kept.

Keep authored `.dfy`, `.tla`, and `.cfg` files, tests, fixtures, dependency
lockfiles, and selected verification evidence tracked. Logs and traces are
not ignored globally: evidence chosen for review should live outside disposable
output directories and contain no credentials or sensitive data. Generate
compiled examples under `.artifacts/` when practical.
