# Verification evidence record

[Study plan](../README.md) · [Setup guide](../docs/SETUP.md)

Copy this template to `evidence/lab-01.md` through `evidence/lab-06.md` at the
repository root when recording a lab result. Create `evidence/` on first use.
Keep records directly in that directory so the navigation above stays valid;
additional records can use names such as `evidence/lab-02-rerun.md`.

Replace prompts with actual facts. A blank field or a planned run is not evidence
of success.

## Identity and claim

- Lab and date:
- Reviewed source revision, including any uncommitted changes:
- Accepted requirements and approval reference:
- Precise claim assessed:
- Satisfiable input examples and expected outcomes:

## Assumptions and boundaries

List input constraints, trusted components, durability and retention assumptions,
recovery assumptions, and excluded behavior. For progress claims, explain the
fairness or scheduling assumptions. Separate agreed decisions from proposals.

## Method and actual run

- Method: proof / model checking / implementation test / manual review.
- Tool and service versions:
- Exact command and working directory:
- Files, configuration, and fixtures used:
- Actual exit result, or “not run”:
- Outcome (choose a category below and explain the evidence):
- Relevant output or tracked artifact link:

| Outcome | Meaning |
| --- | --- |
| Successful verification/check | The stated obligations were discharged, the stated exploration completed without violations of the checked properties, or the documented test passed; report its scope, assumptions, and restrictions. |
| Validated violation | A concrete witness, trace, or observed behavior was checked against the requirements and shows a violation. State whether it concerns the model or implementation. |
| Inconclusive | The claim remains unresolved, for example because an obligation was not proved, a timeout occurred, or exploration was interrupted. |
| Tool failure | An installation, invocation, parsing, configuration, or tool error prevented the intended assessment. |
| Not run | No assessment has been executed. |

A failed proof attempt alone is not a validated violation. A sound program may
need a stronger invariant or additional proof facts. Validate a candidate
counterexample before claiming it demonstrates a defect. For manual review,
record the concrete finding or leave the claim inconclusive; do not label it
successful formal verification. Record checks with different outcomes separately.

For TLC, include model parameters, checked invariants and temporal properties,
exploration mode and restrictions, and whether exploration completed. For tests,
include the boundary exercised, controlled failure point, and observed state.
Avoid credentials or sensitive payloads in recorded output.

## Negative evidence and repair

For a validated violation, describe the witness and explain the violated
requirement. For an inconclusive attempt or tool failure, explain what remains
unknown and how to investigate; do not invent a defect to explain the result.
Record any repair and changes to the contract, assumptions, checks, or test
expectations. Obtain approval before changing accepted behavior or failing-test
expectations. Include actual rerun results and classify their outcomes.

## Model-to-code mapping, when applicable

| Model action or assumption | Concrete operation or component guarantee | Evidence and remaining gap |
| --- | --- | --- |
| To fill in | To fill in | To fill in |

## Assessment

Separate proved, model-checked, tested, assumed, and unverified statements.
Explain what the evidence establishes, its bounds, and a possible observation
that would refute the claim. Record remaining limitations and deferred checks.

## Human completion review

Map the lab completion criteria to the evidence above. Record the review outcome
and remaining work. Leave the lab incomplete until the relevant criteria are met.
