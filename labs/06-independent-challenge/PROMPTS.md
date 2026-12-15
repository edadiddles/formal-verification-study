# Lab 6: LLM prompts

[Lab guide](README.md) · [Worksheet](WORKSHEET.md)

Use these prompts as starting points. Supply the reviewed requirements and
actual evidence yourself. Keep a record of important exchanges in the worksheet.

## Specify and plan

> We are studying: Independently supervise diagnosis and repair without weakening the accepted requirements. Treat the supplied accepted requirements as fixed.
> Separate facts, assumptions, and open questions. Explain your proposed approach
> and test expectations before implementation. Ask about choices that affect
> behavior; do not resolve them silently.

## Lab-specific investigation

> Help diagnose the observed failure without revealing a worked solution. Propose a minimal investigation using the accepted requirements and actual output; wait before making changes.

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
