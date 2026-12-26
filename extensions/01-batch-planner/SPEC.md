# Exercise 1: Bounded batch planner

[Practice track](../README.md) · [Proposal worksheet](../PROPOSAL.md)

**Estimated time:** 3–5 focused hours. **Support:** guided clarification.
**Status:** Unsolved brief; models, proofs, code, and checks are not run.

## Request

A processing service receives an ordered list of jobs, represented by positive
integer resource costs. Plan batches before execution. Every batch shares one
capacity limit. Repeated costs represent separate job occurrences.

## Inputs and required behavior

Inputs are an integer capacity and a finite ordered sequence of integer costs.
Strings, booleans, and other input types are outside the core domain.

1. A request succeeds exactly when capacity is positive and every job cost is
   positive and no greater than capacity. Otherwise it is rejected.
2. Every batch in a successful result has total cost at most the capacity.
3. In a successful result, every input job occurrence appears in exactly one
   batch, preserving order within and between batches.
4. No output batch is empty.
5. Empty input succeeds with no batches if capacity is valid.
6. Capacity must be positive; zero or negative capacity rejects the request.
7. A nonpositive cost or a cost greater than capacity rejects the entire request.
8. Rejection is distinguishable from empty success and returns no partially
   accepted batches.
9. For both success and rejection, the input sequence is unchanged and processing
   terminates for finite input.

The baseline permits multiple valid partitions. It requires neither the fewest
batches nor maximally filled batches. Propose any stricter policy explicitly.

| Capacity | Costs | Outcome |
| --- | --- | --- |
| 5 | `[]` | Success, no batches |
| 5 | `[1]` | Success, `[[1]]` |
| 5 | `[2,3,4,1]` | Both `[[2,3],[4,1]]` and `[[2],[3],[4],[1]]` are permitted |
| 5 | `[5]` | Success, `[[5]]` |
| 5 | `[2,6,1]` | Reject entirely |
| 5 | `[2,0,1]` | Reject entirely |
| 0 | `[]` | Reject |

## Your assignment

Choose the interface, result representation, packing policy, and internal design.
Use the worksheet to propose requirements, a correctness argument, a TLA+ model
scope, a Dafny algorithm, and implementation tests before requesting acceptance.
Stakeholder clarification can be coached in this exercise.

**Reasoning checkpoint:** before requesting LLM-generated properties or solutions,
write one candidate correctness property in plain English and predict a successful
and a rejected case. Preserve your initial reasoning before assistance or repair.

**Communication deliverable:** a one-page explanation for a Python programmer
new to formal verification. Explain what the evidence establishes and leaves open.
