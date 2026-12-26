# Exercise 6: Dependable publication

[Practice track](../README.md)

**Estimated time:** 10–16 focused hours. **Support:** independent proposal followed
by an acceptance review; no preliminary stakeholder interview is supplied.
**Status:** Unsolved brief; all executable checks are not run.

## Request

Our customers sometimes see a new dataset before all its files are available.
Retrying a failed release occasionally makes things worse, and we are worried
that two people publishing around the same time could undo each other's work.

We need publishing to be dependable. Customers should be able to keep using the
service while we recover from failures. Operations also needs a clear answer
about what was published and whether another attempt is safe.

## Assignment

Turn this request into a reviewable requirements and implementation proposal,
including your argument for why it will work. Use your own document structure.
Record assumptions, additions, exclusions, unresolved blockers, and proposed
validation. Submit the proposal for acceptance before implementation.

Build a small local demonstration using the existing distributed foundation
where appropriate. Define the scope yourself and justify it. Preserve the
original proposal and subsequent evidence so the final review can assess both
the implemented system and the quality of the requirements you extracted.

**Reasoning checkpoint:** independently draft a connected TLA+ model fragment and
a Dafny contract for your chosen component before requesting generated versions
or repairs. Record how they support your argument and what would refute it.
Keep the original drafts alongside assistance and later revisions.

**Communication deliverable:** a review packet for a technical decision maker,
including accepted requirements, architecture rationale, formal evidence,
implementation results, a limitations statement, and a decision retrospective.
