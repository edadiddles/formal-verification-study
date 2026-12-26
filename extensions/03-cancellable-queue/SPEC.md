# Exercise 3: Cancelling work

[Practice track](../README.md) · [Proposal worksheet](../PROPOSAL.md)

**Estimated time:** 5–8 focused hours. **Support:** one consolidated clarification
round before proposal review; material blockers can still be raised.
**Status:** Unsolved brief; all executable checks are not run.

## Request from the service owner

Customers submit jobs and occasionally change their minds while waiting. Give
them a way to cancel work we have not started. They should get a clear answer,
not a message saying cancellation worked followed by the job starting anyway.

Workers may pick up a job while a cancellation request is arriving. We need
consistent outcomes that support can explain. We are not asking you to undo work
that has already happened. Keep the first version small enough to run locally.

## Assignment

Prepare your questions together, then propose the requirements and design.
Decide what an answer to an operation means and how you will argue that concurrent
interactions respect it. The proposal must identify failure scope and exclusions.
Use TLA+ for interactions and Dafny for a selected algorithm. Implement only after
acceptance, and investigate observed failures before requesting hints.

**Reasoning checkpoint:** draft one TLA+ action or Dafny loop invariant and predict
an interaction relevant to it before asking the LLM to supply or repair that part.
Preserve the draft and explain what later evidence changed your reasoning.

**Communication deliverable:** an annotated interaction trace explaining a disputed
outcome to a support engineer, with its corresponding requirement and evidence.
