# Independent specification practice

[Study plan](../README.md) · [Proposal worksheet](PROPOSAL.md) · [Assessment](ASSESSMENT.md)

Practice turning a request into a reviewable argument, then into models, proofs,
and a running program. The existing labs are worked reference material. These
exercises are unsolved: no architecture, model, invariant, or implementation is
provided. All executable work and formal checks are **not run**.

## Progression

| Exercise | Brief and stakeholder support | Focus | Focused hours |
| --- | --- | --- | --- |
| [1. Batch planner](01-batch-planner/SPEC.md) | Explicit requirements; guided clarification | Capacity, ordering, conservation | 3–5 |
| [2. Configuration store](02-configuration-store/SPEC.md) | Everyday scenario; learner-led questions | Concurrent changes and stale information | 4–6 |
| [3. Cancellable queue](03-cancellable-queue/SPEC.md) | Outcome request; one consolidated question round | Competing lifecycle operations | 5–8 |
| [4. Recoverable execution](04-recoverable-execution/SPEC.md) | Incident report; proposal before discussion | Recovery and authority of old workers | 6–10 |
| [5. Validation gate](05-validation-gate/SPEC.md) | Several stakeholder voices; proposal-led review | Reconciling readiness and processing outcomes | 8–12 |
| [6. Dataset publication](06-dataset-publication/SPEC.md) | Short business request; independent proposal | Publication visibility across services | 10–16 |

The 36–57 hour estimate includes interpretation, LLM work, models/proofs,
implementation, tests, and a short report. It assumes help with syntax and routine
implementation. Infrastructure setup is separate. Reuse working infrastructure;
keep each implementation a small demonstration of its central behavior.

Begin with Python-only programs. Introduce concurrency and PostgreSQL as needed,
then reuse the S3-compatible storage → Lambda-style handler → Kafka → consumer →
PostgreSQL foundation. A Lambda-style handler may run locally; cloud deployment
is not required. The service chain is available infrastructure, not a prescribed
solution for every problem. Existing CSV/bronze rules do not automatically become
requirements of these independent exercises.

## Working sequence

1. Read only the exercise brief and prepare your interpretation. Use the shared
   worksheet initially; develop your own review structure in later exercises.
2. Conduct the permitted stakeholder interaction. Distinguish source statements,
   inferred requirements, assumptions, and your own additions.
3. Submit a requirements and implementation proposal with a correctness argument,
   tradeoffs, validation plan, unresolved questions, and a small first step.
4. Obtain acceptance before implementation. Acceptance authorizes pursuing the
   approach; it does not certify the design or its assumptions as correct. Record
   claimed coverage of the original needs separately from implementation authorization.
5. Build a TLA+ model, run bounded TLC checks, and investigate counterexamples.
   Identify assumptions needed for progress separately from safety properties.
6. Specify and verify a selected algorithm in Dafny. Preserve accepted behavior
   while repairing proofs. Choose the algorithm yourself and justify its scope.
7. Write the real program. Derive tests from both stakeholder examples and formal
   predicates; agreement with a mistaken predicate alone is insufficient.
8. Challenge the result with a deliberate defect or controlled failure. Diagnose
   it, propose a repair, obtain approval for changed requirements/expectations,
   and preserve before/after evidence.
9. Submit evidence and a retrospective against the original request.

Modeling, proof work, and program implementation should be separately scoped
technical steps with implementation and testing plans before each step. The
first proposal needs a reasoned verification plan, not finished proofs.

For the exercise's TLA+ model and selected Dafny component, identify at least one
substantive requirement each supports and explain how the chosen abstraction or
algorithm relates to that requirement. Include a satisfiable normal case and a deliberately violating
variant targeting the relevant property. Keep the assessed requirement fixed;
label any changed actions, implementation, or assumptions in the variant. Check
a concrete witness before calling a failed proof a violation. An unexpectedly
passing variant is a coverage finding to investigate; an inconclusive negative
check remains unresolved. A controlled program failure alone does not replace
these checks of the formal artifacts. Peripheral helper proofs do not by
themselves establish central business claims.

Keep each accepted requirements version and record later revisions. Propose
additional requirements explicitly. Do not turn an assumption into a stakeholder
requirement without agreement. A clarification that changes accepted behavior
requires a versioned revision, not a silent reinterpretation.

## Acceptance and learning through consequences

Proposal acceptance emphasizes the strength and reviewability of your argument.
A reasoned risky choice can be accepted. The facilitator must not optimize the
architecture for you or prevent foreseeable learning opportunities.

Authorization and business coverage are separate judgments in every exercise.
A scoped experiment can proceed while original needs remain deferred, excluded,
or unresolved. Preserve those gaps for final assessment; approval does not erase
them. A genuine stakeholder change to the request must be recorded as such.

During execution, retain accepted choices long enough to observe their effects.
The facilitator reports evidence without automatically diagnosing it or supplying
a repair. Ask for hints when wanted. An unsupported claim is not established by
approval, and an accepted risk is not a verified guarantee.

Final assessment emphasizes whether the requirements captured the original need,
what assumptions or omissions mattered, and how you worked through consequences.
A program can implement its specification perfectly and still miss the business
need. Discovering and repairing a poor decision is a successful learning outcome.
Consequences must follow disclosed scenarios or explicit scope changes, never
secret rules introduced to force a preferred architecture.

## LLM roles

Use explicit roles in the conversation; separate agents are unnecessary.

**Stakeholder:** “Answer my questions from the exercise's business context.
Do not volunteer a checklist of ambiguities, design advice, or proof hints.
Keep decisions consistent and record agreed clarifications.”

**Proposal reviewer:** “Assess whether my argument is explicit and reviewable.
Separate unsupported claims from acknowledged risks. Do not replace my design
with your preferred approach. Record acceptance, requested revisions, or blockers.”

**Implementation assistant:** “Work only from the accepted proposal. Present a
scoped implementation and testing plan. Keep contracts and expected results fixed
unless I approve a revision. Implement my accepted decisions faithfully; do not
silently redesign them or add safeguards that conceal their consequences. Report
contradictions and proposed design changes for my decision. Ordinary local coding
corrections within the approved design may proceed; changes to architecture,
assumptions, or safeguards require review. Show actual tool output and its limits.
Let me interpret design-related failures before supplying a diagnosis or repair,
unless I request that help.”

**Facilitator:** Read the [facilitator guide](facilitator/GUIDE.md) only when
acting in that role. Learners can leave it unopened until retrospective review.
Its context supports consistent answers; it is not a hidden grading specification.

## Evidence and communication

Use the existing [evidence template](../templates/EVIDENCE.md), placing records
at `evidence/extension-01.md`, etc., so its relative navigation stays valid.
Include source identity, exact commands, actual output, proof assumptions, model
bounds/restrictions, and requirement-to-evidence links.

Distinguish a discharged proof, a completed finite model check, a test, an
assumption, an inconclusive attempt, and a tool failure. A failed proof alone is
not a validated violation. A Dafny proof does not automatically verify handwritten
Python; document that correspondence boundary. A finite trace check is not an
unbounded refinement or liveness proof.

Progressively author more yourself: plain-language invariants first, then TLA+
actions and Dafny contracts, then full invariant-preservation arguments. Explain
what you wrote and what the LLM supplied. Later, attempt an inductive safety
argument beyond the finite TLC configurations.

Each brief has a reasoning checkpoint. Save your initial attempt before asking
the LLM to generate or repair that part, then retain the feedback and your revised
explanation. Incorrect initial attempts are useful evidence of learning. The
checkpoint establishes authorship and reasoning, not a requirement to stop using
the LLM after the attempt. Keep later drafts distinct from the original.

Each exercise specifies a communication deliverable. Evaluate its audience,
claim precision, evidence, and limitations; polished PDFs alone are not evidence.
