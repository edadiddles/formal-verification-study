# Lab 6: Independent ETL challenge

[Study plan](../../README.md) · [Previous lab](../05-pipeline-correspondence/README.md)

**Estimated hands-on time:** 6–10 hours. Reading, setup, and review are
included in the study's separate shared allowance.

**Status:** Study guide and prompts prepared. Executable starters, seeded
variants, run commands, hints, and worked solutions await implementation and
validation. These exercises describe intended work, not completed verification.

## Goal

Independently supervise diagnosis and repair without weakening the accepted requirements.

## Learning objectives

- Direct an LLM with fewer hints.
- Reject unsupported verification claims.
- Assemble reproducible formal and implementation evidence.

## Preparation and reading

Revisit the documentation relevant to the observed defects and proposed repairs. No new core reading is required.

Bring this question to the exercise: **Does the evidence support the claim, or only a narrower statement?**

Read the [setup guide](../../docs/SETUP.md). Bring the previous lab’s reviewed requirements and evidence.

## Exercises

1. Begin with the challenge variant when it is available. Attempt it before opening hints or the worked solution.
2. Review and fix the accepted requirements, assumptions, and test expectations before asking for repairs.
3. Ask the LLM to diagnose undisclosed seeded defects using actual tool output.
4. Review proposed repairs for weakened contracts, disabled checks, or assumptions excluding real failures.
5. Use controlled failure points at commit and acknowledgment boundaries, rather than timing-dependent sleeps.
6. Submit formal-check results, failure experiments, and a limitations report. Reject at least one unsupported claim with a concrete explanation.

## Completion criteria

- Reviewed requirements preserved through the repair.
- An explained defect, repair, and reproducible formal checks.
- Implementation evidence from controlled failure experiments.
- A report separating proved, model-checked, tested, assumed, and unverified claims.
- At least one explicitly rejected unsupported verification claim, with a concrete explanation of why its evidence is insufficient.

Use the [LLM prompts](PROMPTS.md) and fill in your [worksheet](WORKSHEET.md).
Keep reproducible results using the [evidence template](../../templates/EVIDENCE.md).
Review the criteria with a human before marking this lab complete.

## Hints and solutions

Hints and worked solutions will be added separately when the executable lab is
implemented and checked. Their absence is intentional at this scaffolding stage.
Do not treat an LLM-generated answer as the validated reference solution.
