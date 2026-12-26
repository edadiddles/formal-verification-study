# Exercise 4: Work after a worker disappears

[Practice track](../README.md)

**Estimated time:** 6–10 focused hours. **Support:** submit a proposal first;
clarify material uncertainties during review.
**Status:** Unsolved brief; all executable checks are not run.

## Incident report

Last week a worker stopped responding halfway through a job. We manually started
another worker so the customer would not wait forever. The original worker then
came back and submitted its old result. We had two workers claiming success and
could not explain which result the customer should trust.

We need unattended recovery when workers disappear. A worker coming back late
must not be able to undo the recovery. Support needs a meaningful answer about
the accepted result. We can tolerate some repeated computation if necessary.

## Assignment

Using this report, independently prepare a reviewable requirements and implementation
proposal, including why your approach should work and the conditions it depends on.
Use Python worker processes and shared storage as appropriate. Reuse existing
infrastructure where useful, keeping the demonstration narrowly scoped.

Choose your model, proof component, and failure experiments. Request implementation
acceptance before proceeding; the reviewer will not select a recovery architecture
for you.

**Reasoning checkpoint:** write an invariant-preservation argument for one of your
chosen operations before asking the LLM to assess or repair it. Save the initial
argument and identify the observation that would refute it.

**Communication deliverable:** a claim → argument → evidence report identifying
what prevents an old worker from invalidating recovery and what remains assumed.
