# Exercise 2: Shared configuration

[Practice track](../README.md) · [Proposal worksheet](../PROPOSAL.md)

**Estimated time:** 4–6 focused hours. **Support:** you lead clarification.
**Status:** Unsolved brief; all executable checks are not run.

## Request from the operations lead

We have a small settings editor used by several operators. People leave it open,
make changes, and save later. Sometimes one person's changes disappear after
someone else saves. Nobody is sure whose settings actually took effect.

We want people to know whether their change was accepted. A collection of related
settings should take effect together. An unsuccessful save should leave things
as they were. We do not need an elaborate user interface for the demonstration.

## Assignment

Lead the clarification conversation. Identify the behavior the request commits
to and the decisions you are proposing. Prepare your requirements, assumptions,
architecture, argument, and scoped validation plan for review before implementation.

Start with a small Python demonstration; choose its interface and storage needs.
Do not treat a particular concurrency-control mechanism as part of the request.
Model competing operations in TLA+ and select a state-changing algorithm for Dafny.

**Reasoning checkpoint:** before requesting a generated property or contract,
draft one yourself and predict an interaction that would challenge it. Keep the
initial draft, subsequent LLM feedback, and your revised explanation.

**Communication deliverable:** a concise requirements table and an explanation of
one invariant's initialization, preservation, and relevance to the user's problem.
