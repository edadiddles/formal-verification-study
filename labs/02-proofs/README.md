# Lab 2: Can we trust this proof?

[Study plan](../../README.md) · [Previous lab](../01-specifications/README.md) · [Next lab](../03-concurrency/README.md)

**Estimated hands-on time:** 4–6 hours. Reading, setup, and review are
included in the study's separate shared allowance.

**Status:** Study guide and prompts prepared. Executable starters, seeded
variants, run commands, hints, and worked solutions await implementation and
validation. These exercises describe intended work, not completed verification.

## Goal

Supervise a sequential Dafny proof against the accepted bronze contract.

## Learning objectives

- Read sequences, sets, and quantified properties.
- Explain initialization, preservation, and use of a loop invariant.
- Explain termination and audit unchecked assumptions.
- Distinguish a validated violation from an inconclusive proof attempt or tool failure.

## Preparation and reading

Read [Dafny tutorial](https://dafny.org/latest/OnlineTutorial/guide): Loop Invariants and Termination; [Collection Types](https://dafny.org/latest/OnlineTutorial/ValueTypes): the Sets and Sequences sections, stopping before Multisets.

Bring this question to the exercise: **What remains true after every iteration, and what decreases?**

Read the [setup guide](../../docs/SETUP.md). Bring the previous lab’s reviewed requirements and evidence.

## Exercises

1. Bring the reviewed contract from Lab 1 and write expected behavior for empty input, repeated lines, distinct text, and different files.
2. Ask the LLM to propose a sequential algorithm and proof obligations before implementing it.
3. Review the invariant and termination argument in plain language.
4. Once executable materials are available, run the verifier yourself and return its actual diagnostic output to the LLM.
5. Challenge preservation, completeness, uniqueness, and file independence using seeded defects while keeping the accepted contract fixed.
6. Inspect assumptions and verification settings; explain whether a proof applies to the implementation actually checked.
7. Classify the lab's supplied diagnostic cases: a successful check, a defect with a validated witness, an unproved obligation in a sound implementation, a timeout, and a tool error. Explain which justify an implementation repair and which require investigation. Label supplied transcripts as supplied examples; only describe a case as your own run if you executed it.

## Completion criteria

- Actual successful verification of the accepted contract, with command and version.
- An explained invariant and termination argument.
- Recorded verification failures for seeded defects, validated witnesses of their violated requirements, and reviewed repairs.
- Correct classifications and explanations for the diagnostic cases, including why an unproved obligation or timeout alone does not establish a defect.
- An explicit statement that this does not automatically verify a Python translation.

Use the [LLM prompts](PROMPTS.md) and fill in your [worksheet](WORKSHEET.md).
Keep reproducible results using the [evidence template](../../templates/EVIDENCE.md).
Review the criteria with a human before marking this lab complete.

## Hints and solutions

Hints and worked solutions will be added separately when the executable lab is
implemented and checked. Their absence is intentional at this scaffolding stage.
Do not treat an LLM-generated answer as the validated reference solution.
