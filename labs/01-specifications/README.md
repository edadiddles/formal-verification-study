# Lab 1: Can we trust this specification?

[Study plan](../../README.md) · [Next lab](../02-proofs/README.md)

**Estimated hands-on time:** 2–3 hours. Reading, setup, and review are
included in the study's separate shared allowance.

**Status:** Study guide and prompts prepared. Executable starters, seeded
variants, run commands, hints, and worked solutions await implementation and
validation. These exercises describe intended work, not completed verification.

## Goal

Review what a contract permits before trusting a proof.

## Learning objectives

- Explain preconditions, postconditions, and vacuous satisfaction.
- Express uniqueness, preservation, and completeness for a completed operation.
- Distinguish line-content identity from line position and file identity.

## Preparation and reading

Read [Dafny tutorial](https://dafny.org/latest/OnlineTutorial/guide): Introduction, Methods, Pre- and Postconditions.

Bring this question to the exercise: **Can an implementation return no records and still satisfy this contract?**

Read the [setup guide](../../docs/SETUP.md). Begin with concrete input/output examples; no prior verification experience is assumed.

## Exercises

1. Use a tiny absolute-value function to explain why a nonnegative result is an incomplete contract.
2. Describe bronze behavior for an empty input, repeated lines, whitespace differences, and identical text in two files.
3. Ask the LLM for a contract over abstract file identities and line text. Review the assumptions before accepting it.
4. Challenge a uniqueness-only contract with an implementation that returns no records.
5. Challenge a contract that deduplicates across files and one whose precondition excludes every input.
6. Write a stronger contract and provide at least one input satisfying its preconditions. Separate operation-level completeness from eventual pipeline progress.

## Completion criteria

- Concrete witnesses exposing each weak contract.
- A reviewed, satisfiable contract covering preservation, completeness, uniqueness, and file independence.
- An explanation of why a proof of the weak contract would be insufficient.

Use the [LLM prompts](PROMPTS.md) and fill in your [worksheet](WORKSHEET.md).
Keep reproducible results using the [evidence template](../../templates/EVIDENCE.md).
Review the criteria with a human before marking this lab complete.

## Hints and solutions

Hints and worked solutions will be added separately when the executable lab is
implemented and checked. Their absence is intentional at this scaffolding stage.
Do not treat an LLM-generated answer as the validated reference solution.
