# Lab 5: Does the implementation match the model?

[Study plan](../../README.md) · [Previous lab](../04-distributed-failures/README.md) · [Next lab](../06-independent-challenge/README.md)

**Estimated hands-on time:** 5–8 hours. Reading, setup, and review are
included in the study's separate shared allowance.

**Status:** Study guide and prompts prepared. Executable starters, seeded
variants, run commands, hints, and worked solutions await implementation and
validation. These exercises describe intended work, not completed verification.

## Goal

Connect the formal model to a local S3 → Kafka → Python → PostgreSQL pipeline.

## Learning objectives

- Resolve input and infrastructure contracts before implementation.
- Map concrete effects to model actions.
- Use boundary tests to investigate correspondence gaps.

## Preparation and reading

Read [S3 notifications](https://docs.aws.amazon.com/AmazonS3/latest/userguide/EventNotifications.html), [event structure](https://docs.aws.amazon.com/AmazonS3/latest/userguide/notification-content-structure.html), [PostgreSQL unique indexes](https://www.postgresql.org/docs/current/indexes-unique.html), and [INSERT](https://www.postgresql.org/docs/current/sql-insert.html): ON CONFLICT.

Bring this question to the exercise: **Which documented component guarantees justify each modeled action?**

Read the [setup guide](../../docs/SETUP.md). Bring the previous lab’s reviewed requirements and evidence.

## Exercises

1. Resolve the open design decisions in the root study plan before implementing dependent behavior.
2. Plan the pipeline in small slices, starting with a happy path and visible operational failures.
3. Extend the model to notification receipt, versioned reads, partial Kafka publication, and notification acknowledgment.
4. Run TLC on the extended model: check safety and progress separately, recording properties, parameters, restrictions, and recovery/fairness assumptions. Classify each result; Lab 4's narrower checks do not establish these extended claims.
5. Map each modeled action to concrete publisher, consumer, or SQL operations; name trusted component guarantees.
6. Exercise same-file duplicate lines, cross-file identical text, replacement versions, partial publication, and replay.
7. Perform an end-to-end run and document which implementation behaviors the model abstracts away.

## Completion criteria

- An agreed input, notification, message, database, and recovery contract.
- Completed safety and progress checks of the extended finite model, with actual output, checked properties, model bounds, restrictions, and recovery/fairness assumptions. Inconclusive attempts leave these claims unverified.
- A runnable local happy path and tests of every agreed bronze property.
- A model-to-code mapping and explicit correspondence gaps.
- Recorded end-to-end results and recovery experiments.

Use the [LLM prompts](PROMPTS.md) and fill in your [worksheet](WORKSHEET.md).
Keep reproducible results using the [evidence template](../../templates/EVIDENCE.md).
Review the criteria with a human before marking this lab complete.

## Hints and solutions

Hints and worked solutions will be added separately when the executable lab is
implemented and checked. Their absence is intentional at this scaffolding stage.
Do not treat an LLM-generated answer as the validated reference solution.
