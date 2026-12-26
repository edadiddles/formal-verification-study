# Requirements and implementation proposal

[Practice track](README.md) · [Assessment](ASSESSMENT.md)

Copy this worksheet into your exercise work area. Use it as scaffolding for the
early exercises; later exercises should use a structure you develop yourself.
Keep the proposal short enough to review. One page can suffice initially.

## Request and interpretation

- Exercise, proposal version, date:
- Original request and stakeholder statements:
- Outcome, users, and consequences of failure:
- Scope and explicit exclusions:

## Requirements

| ID | Observable requirement | Source: stated / interpretation / proposed addition | Example and acceptance criterion |
| --- | --- | --- | --- |
| R-01 | To fill in | To fill in | To fill in |

Avoid unqualified words such as safe, complete, fast, or reliable. State what
observation would demonstrate a breach. Where several outputs are permitted,
write acceptance criteria that permit them rather than imposing one accidentally.

## Assumptions, decisions, and open questions

| Item | Assumption / design decision / unanswered question | Basis and rationale | Consequence if false; needs acceptance? |
| --- | --- | --- | --- |
| To fill in | To fill in | To fill in | To fill in |

Identify which uncertainties block acceptance and which you propose to own as
explicit assumptions or tradeoffs. Do not ask the stakeholder to choose every
technical detail. Keep a dated clarification log.

## Proposed design and argument

Describe responsibilities, state ownership, operations, and external effects.
Explain why the design should meet each requirement, including what prevents
forbidden behavior and what enables progress. State tradeoffs and accepted risks.
Discuss material boundaries: integrity, security/privacy, recovery/availability,
resource use, and duplicate or irreversible effects. Avoid speculative machinery
for unknown scale. Identify safeguards in this slice and work deferred explicitly.

## Verification and validation plan

| Requirement | Candidate model property / Dafny obligation | Implementation observation or test | Assumptions and remaining gap |
| --- | --- | --- | --- |
| R-01 | To fill in | To fill in | To fill in |

Explain the TLA+ abstraction and intended finite exploration, the algorithm
chosen for Dafny, and how real program behavior will be connected to both.
Keep independently derived stakeholder examples. Identify what would refute your
argument. Verification statements must match the scope actually checked.

For each formal artifact, identify a substantive requirement it supports and
explain the connection. Plan a satisfiable normal case and a deliberately violating
variant targeting that requirement, keeping the assessed requirement fixed. A
peripheral helper proof alone does not establish the central business claim.

## Proposed first implementation step

State the goal, affected parts, observable acceptance criteria, implementation
sequence, and focused test scenarios with expected outcomes. Identify prerequisites,
unknowns, and deferred behavior. Include before/after measures when code is added.

## Acceptance record

- Authorization decision: pending / accepted for scoped implementation / revision requested.
- Reviewer, date, and accepted proposal version:
- Argument supporting acceptance; acknowledged risks and unresolved blockers:
- Authorized next step:

Record coverage of the original request separately from authorization:

| Original need or source statement | Claimed covered / deferred / excluded / unresolved | Rationale, limitation, and agreed disposition |
| --- | --- | --- |
| To fill in | To fill in | To fill in |

Acceptance permits pursuing the approach; it is not a proof that it is correct
or a declaration that every original need is covered. Keep deferred, excluded,
and unresolved needs visible in the final assessment. Record an explicit change
to the original request separately from an implementation scope reduction.
