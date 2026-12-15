# Lab 3: What changes with concurrency?

[Study plan](../../README.md) · [Previous lab](../02-proofs/README.md) · [Next lab](../04-distributed-failures/README.md)

**Estimated hands-on time:** 3–4 hours. Reading, setup, and review are
included in the study's separate shared allowance.

**Status:** Study guide and prompts prepared. Executable starters, seeded
variants, run commands, hints, and worked solutions await implementation and
validation. These exercises describe intended work, not completed verification.

## Goal

Find a duplicate-insert race and identify the required atomicity boundary.

## Learning objectives

- Describe a state, action, and invariant in TLA+.
- Read an interleaving counterexample.
- Distinguish modeled atomicity from a database guarantee.

## Preparation and reading

Read [Specifying Systems](https://lamport.azurewebsites.net/tla/book.html): Chapter 2; [TLC guide](https://www.docs.tlapl.us/using:tlc:start): introduction and basic invocation.

Bring this question to the exercise: **Where does one modeled action begin and end?**

Read the [setup guide](../../docs/SETUP.md). Bring the previous lab’s reviewed requirements and evidence.

## Exercises

1. Describe two workers that separately check whether a file/line pair exists and then insert it.
2. Ask the LLM to identify state variables and actions before producing a TLA+ model.
3. Ensure the model can represent duplicate rows: using only a set of pairs can conceal this defect.
4. With executable materials available, run TLC and explain the duplicate-insert trace action by action.
5. Replace the unsafe operation with an atomic modeled operation and rerun the checked invariant.
6. Explain which concrete database operation would need to justify that atomicity; list the correspondence still unverified.

## Completion criteria

- A counterexample demonstrating the race.
- A completed check of the repaired finite model with recorded parameters.
- An explanation of the representation of duplicate rows and the assumed atomicity.

Use the [LLM prompts](PROMPTS.md) and fill in your [worksheet](WORKSHEET.md).
Keep reproducible results using the [evidence template](../../templates/EVIDENCE.md).
Review the criteria with a human before marking this lab complete.

## Hints and solutions

Hints and worked solutions will be added separately when the executable lab is
implemented and checked. Their absence is intentional at this scaffolding stage.
Do not treat an LLM-generated answer as the validated reference solution.
