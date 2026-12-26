# Exercise 5: When is a file ready?

[Practice track](../README.md)

**Estimated time:** 8–12 focused hours. **Support:** reconcile written stakeholder
input independently; use proposal review for remaining questions.
**Status:** Unsolved brief; all executable checks are not run.

## Notes from the product discussion

**Analytics:** “Please stop making files available before the required checks are
finished. Some checks take longer than others. We need a dependable ready signal.”

**Operations:** “Responses sometimes arrive late or get delivered again. We need
to understand the outcome of processing an upload, even if it produced no data
rows. Investigating these files currently takes too much manual work.”

**Product:** “Customers should know whether they can use their upload or need to
fix something. We do not want an upload that was already dealt with to become
confusing again because an old response finally arrived.”

## Assignment

Produce your own proposal structure. Reconcile the statements, identify the
meaning of outcomes, and distinguish requirements from your additions. Present
a small design and a reasoned case for acceptance before implementing it.

Use the S3/Lambda-style/Kafka/consumer/PostgreSQL foundation as appropriate.
Keep the validators themselves simple; the subject is coordination and the
meaning of completion, not sophisticated data analysis. Select the formal
properties, Dafny component, and observations needed to challenge your argument.

**Reasoning checkpoint:** draft a small Dafny lemma or proof fragment supporting
your chosen business claim before requesting a generated version or repair.
Retain the initial attempt and explain the connection to your requirements.

**Communication deliverable:** a model-to-code mapping and a short status explanation
for product and operations. Make differences in their concerns explicit.
