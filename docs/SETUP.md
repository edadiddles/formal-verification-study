# Study setup

[Study plan](../README.md) · [Evidence template](../templates/EVIDENCE.md)

## Current state

Lab 5 includes a runnable [CSV policy model](../labs/05-pipeline-correspondence/tla/README.md)
and [actual TLC evidence](../evidence/lab-05.md). The local JAR at
`.tools/tla2tools.jar` was used with Java; its hash and reported build are recorded
with each run. No new dependencies were installed for this model step.

The [Dafny proof](../labs/05-pipeline-correspondence/dafny/README.md) now has a
reproducible verification harness and [recorded evidence](../evidence/lab-05-dafny.md).
Python implementation and automated implementation tests come next.
The CSV tokenizer and end-to-end infrastructure remain unverified.
Pinned runtime and service choices for the pipeline are still pending.

## Tools by stage

| Stage | Expected tools | Scope |
| --- | --- | --- |
| Labs 1–2 | Dafny and its supported verification toolchain | Contracts and sequential proofs |
| Labs 3–4 | TLA+/TLC and a compatible Java runtime | Finite models, safety, and progress |
| Labs 5–6 | Docker Compose, S3-compatible storage, Kafka, Python, PostgreSQL | Local pipeline and controlled failure experiments |

Before each executable stage, approve its implementation and testing plan,
choose compatible pinned versions, and record installation and check commands.
Use existing tools where appropriate. Approve new external dependencies before
adding them. Never substitute illustrative output for an actual tool run.

## Local files

The root `.gitignore` reserves `.tools/` for downloaded tools, `.local/` for
service data and machine-specific files, and `.artifacts/` for disposable runs.
Python environments, caches, local `.env` files, and TLC `states/` directories
are also ignored. Shareable `.env.example` files remain trackable.

Use synthetic data and development credentials for the local study. Keep actual
credentials out of tracked configuration, logs, and transcripts. Keep reviewed
requirements, authored `.dfy`, `.tla`, and `.cfg` files, fixtures, lockfiles, and
selected evidence in version control. Copy the evidence template to
`evidence/lab-01.md` through `evidence/lab-06.md`, directly under the root
`evidence/` directory. Create that directory when recording the first result.
Keep this depth so the template's navigation links remain valid. Additional
records can use names such as `evidence/lab-02-rerun.md`.

## Before the pipeline stage

Resolve the open design choices in the [study plan](../README.md), including
the [CSV contract](../labs/05-pipeline-correspondence/INPUT_CONTRACT.md), tokenizer
validation, versioned reads, notification transport and acknowledgments, Kafka
envelopes, JSONB equality, and recovery assumptions.
Choose a protocol with declared guarantees before writing implementation code.
A local setup does not establish production security, scale, or high availability.

## Validation at each stage

Run the documented verifier or checker yourself. Record its version, exact
invocation, checked file revision, configuration, exit result, and relevant
output. For model checking, distinguish completed exploration from simulation,
interrupted runs, and restricted exploration. Record bounds and all assumptions.
Classify each outcome using the evidence template: successful verification/check,
validated violation, inconclusive, tool failure, or not run. A timeout or an
unproved obligation does not itself demonstrate incorrect software. Confirm a
candidate counterexample against the requirements before calling it a violation.
For pipeline tests, state the injected failure and the observed database and
progress state. A passing experiment supports the exercised behavior; it is
not a proof of correspondence between the model and the implementation.
