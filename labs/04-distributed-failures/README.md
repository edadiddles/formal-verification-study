# Lab 4: What changes with failures?

[Study plan](../../README.md) · [Previous lab](../03-concurrency/README.md) · [Next lab](../05-pipeline-correspondence/README.md)

**Estimated hands-on time:** 4–6 hours. Reading, setup, and review are
included in the study's separate shared allowance.

**Status:** Study guide and prompts prepared. Executable starters, seeded
variants, run commands, hints, and worked solutions await implementation and
validation. These exercises describe intended work, not completed verification.

## Goal

Reason about Kafka consumption, database durability, offset commits, and recovery.

## Learning objectives

- Separate safety from eventual progress.
- Identify crash windows and ambiguous outcomes.
- State recovery, retention, and fairness assumptions explicitly.

## Preparation and reading

Read [Kafka design](https://kafka.apache.org/41/design/design/): Message Delivery Semantics; [Specifying Systems](https://lamport.azurewebsites.net/tla/book.html): Section 8.1, Temporal Formulas (stop before 8.2), and Section 8.4, Weak Fairness (stop before 8.5). Sections 8.2–8.3 and the rest of Chapter 8 are optional for this lab.

Bring this question to the exercise: **Which failures are allowed, and what must eventually happen for recovery to make progress?**

Read the [setup guide](../../docs/SETUP.md). Bring the previous lab’s reviewed requirements and evidence.

## Exercises

1. Start with a small Kafka-to-PostgreSQL model and identify volatile versus durable state.
2. Model consumption, database commits, offset commits, crash, restart, and replay as separate actions.
3. Find a lost-record execution when progress is committed before rows are durable.
4. Explore a crash after the database commit but before the offset commit, including success without confirmation.
5. Check repaired safety properties separately from progress properties.
6. Remove a progress assumption and explain the resulting non-progress execution. Record all model bounds and restrictions.

## Completion criteria

- An explained lost-record counterexample.
- Checked safety properties for the repaired model.
- A separate progress result with explicit recovery and fairness assumptions.
- A demonstration of the limits of that progress claim.

Use the [LLM prompts](PROMPTS.md) and fill in your [worksheet](WORKSHEET.md).
Keep reproducible results using the [evidence template](../../templates/EVIDENCE.md).
Review the criteria with a human before marking this lab complete.

## Hints and solutions

Hints and worked solutions will be added separately when the executable lab is
implemented and checked. Their absence is intentional at this scaffolding stage.
Do not treat an LLM-generated answer as the validated reference solution.
