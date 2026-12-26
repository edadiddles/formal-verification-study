# Lab 5: LLM prompts

[Lab guide](README.md) · [Worksheet](WORKSHEET.md)

Use these prompts as starting points. Supply the reviewed requirements and
actual evidence yourself. Keep a record of important exchanges in the worksheet.

## Current formal-model slice

> Review INPUT_CONTRACT.md and tla/CSVRows.tla before proposing changes. The
> tokenizer is a trusted boundary; extraction preserves repeated accepted rows;
> bronze deduplication is a later step. Check header rejection, null versus empty
> string, wrong-width rejection with continuation, exact mapping, and provenance.
> Inspect each configuration's input domain, mutation setting, and fairness
> assumptions. Keep the reference properties fixed when diagnosing a mutation.
> Report finite TLC results separately from the later Dafny proof and Python
> implementation. Do not infer an end-to-end pipeline guarantee from this slice.

## Specify and plan

> We are studying: Connect the formal model to a local S3 → Kafka → Python → PostgreSQL pipeline. Treat the supplied accepted requirements as fixed.
> Separate facts, assumptions, and open questions. Explain your proposed approach
> and test expectations before implementation. Ask about choices that affect
> behavior; do not resolve them silently.

## Lab-specific investigation

> List unresolved design choices and map model actions to proposed implementation effects. Do not choose an unresolved contract silently or claim a correspondence proof from tests.

## Review a proposed result

> Review this specification, implementation, or model against the accepted
> requirements. Identify a concrete counterexample if possible. Check for
> vacuous preconditions, missing behaviors, unchecked assumptions, disabled
> obligations, and restrictions that hide failures. Distinguish what the tool
> checked from what you infer. Cite relevant supplied code and actual output.

## Respond to tool feedback

> Here are the exact command, tool version, exit result, and output, followed by
> the accepted requirements. First classify the result as successful
> verification/check, validated violation, inconclusive, tool failure, or not
> run. An unproved obligation or timeout alone does not establish a defect.
> Validate a candidate counterexample against the requirements. Explain what
> remains unknown before proposing a minimal repair or investigation.
> Preserve the requirements and test expectations. Do not report a
> successful rerun until its real output is available. If a contract change is
> needed, present it for approval separately.

## Assess the final claim

> State the narrowest claim supported by this evidence. Separate proved,
> model-checked, tested, assumed, and unverified statements. List the model
> parameters and execution restrictions where applicable. What observation
> would contradict the claim, and what remains outside its scope?
