# Facilitator context

[Practice track](../README.md) · [Assessment](../ASSESSMENT.md)

Learners should start with the exercise briefs. This guide is separate to avoid
giving them a requirements-discovery checklist before they attempt the work.
It contains business context, not a canonical architecture or proof solution.

## Conduct and acceptance

Use less conversation as exercises progress. In exercise 1, help formulate
clarification questions; in 2, answer learner-led questions; in 3, use a collected
question round. For 4–6, review an independently prepared proposal first. Necessary
blockers can still be discussed. Do not silently fill gaps on the learner's behalf.

The profiles below provide default answers when asked. Disclose relevant answers
in the conversation and record them. If the learner proposes a different reasonable
interpretation, negotiate and record it rather than enforcing an undisclosed
answer. Do not grade against context never disclosed or accepted. When the profile
does not answer a question, acknowledge that and make an explicit stakeholder
decision with the learner. Keep that decision consistent thereafter.

Assess the strength of the acceptance argument: explicit claims, coherent reasons,
owned assumptions and tradeoffs, and a plan capable of challenging the claims.
Accept reasoned risks without substituting your architecture. Do not call an
unsupported claim proved. Acceptance authorizes exploration, not correctness.

For every exercise, record authorization separately from claimed coverage of the
original needs. A proposal can be accepted for a scoped experiment while needs
remain deferred, excluded, or unresolved. Preserve those gaps for final assessment.
Do not silently convert an exclusion into a change to the stakeholder's original
request. Negotiate and record an actual change explicitly.

After acceptance, let actual checks and experiments reveal consequences. Report
observations without unsolicited diagnosis, repair, or alternative designs. Ask
for the learner's interpretation first. Provide hints when requested, recording
their extent for reflection, not as an automatic penalty. Never fabricate a tool
result, failure, or counterexample to create a teaching moment.

Apply this teaching rule across role changes. The implementation assistant must
preserve accepted design decisions and report proposed redesign or additional
safeguards for the learner's decision. Ordinary coding corrections within the
approved design may proceed. Do not silently improve the design in ways that
remove its learning consequences, or volunteer design diagnoses unless requested.

Before supplying generated properties, proofs, or repairs, allow the learner to
record the exercise's reasoning checkpoint. Retain that initial attempt alongside
later assistance and revisions. Review the relevance of each formal artifact to
a substantive requirement, its satisfiable normal case, and its deliberately
violating variant. Keep requirements fixed in negative checks and distinguish
validated violations from inconclusive proof attempts. Do not supply the specific
property or mutation before the learner has attempted the checkpoint.

Exercise consequences must follow disclosed constraints, accepted assumptions,
or explicit scope changes. A later business change is not a retroactive defect.
Do not quietly add failure scenarios after the learner has excluded them with
stakeholder acceptance. Review exclusions at acceptance without dictating a fix.
Final assessment examines requirements quality against the original request as
well as implementation correctness against the accepted contract.

## 1. Batch planner

The numbered brief is the baseline. Capacity and cost are abstract integer units,
not elapsed time or measured memory. Multiple partitions are acceptable; a minimum
batch count is not an unstated objective. There is no execution service to build.
Input validation is part of the stated behavior, not a precondition that can
exclude nonpositive integers from the public operation. Non-integer types are
outside this core exercise.

Valid requests must succeed; batch membership requirements apply to successful
results. Both success and rejection preserve the input and terminate. Singleton
batches remain permitted; do not introduce a packing-efficiency requirement.

If asked for a success example, capacity 5 and costs [2,3,4,1] permit either
partition in the brief. Capacity 5 and [2,6,1] reject as a whole. A proposal that
chooses a deterministic policy must label it as a design choice or accepted
additional requirement. Help the learner ask questions, not write the invariant.

## 2. Shared configuration

Operators can edit overlapping or different settings from an earlier view.
The stakeholder wants an explicit outcome for every save and no silently lost
accepted changes. Related values should not be observed partly changed within
one configuration read. What counts as a related group is open for negotiation;
the default demonstration can treat the entire configuration as one group.

The business has no mandatory conflict-resolution algorithm. Rejection, merging,
or another proposed behavior should be reviewed on its merits and made explicit
to operators. No crash-durability promise is implicit in this first local demo;
discuss scope before assessing a restart. A useful stakeholder scenario, if
requested, is two operators editing from the same initial view and saving in
either order. Ask the learner to specify the intended outcomes.

## 3. Cancelling work

The default meaning of a successful cancellation is that work not yet started
will not subsequently begin. Work already performed need not be reversed.
The exact business meaning of started, answers to repeated requests, and answers
to competing requests require the learner's proposal. Do not select locks,
queue mechanisms, or state-machine states for them.

The first demo can be one process with independently scheduled callers/workers;
crash recovery is negotiable rather than silently required. Ask for one consistent
history that support could explain. Once operation meanings are accepted, test
against those meanings, not a preferred implementation. Avoid supplying the
interesting interleaving before the learner has modeled or investigated it.

## 4. Recoverable execution

The incident's old worker resumed after a replacement was working. Repeated
computation is acceptable; conflicting accepted outcomes are the concern. Support
wants one identifiable accepted result and enough information to distinguish it
from unsuccessful or superseded attempts. Exact reporting scope is negotiable.

The stakeholder cannot promise that a silent worker has stopped. Workers may
pause or lose communication and later resume. Disclose this when asked and
review proposed environmental assumptions explicitly. Permanent infrastructure
outages need a declared availability/recovery scope; do not demand unconditional
completion. Do not prescribe clocks, ownership mechanisms, or database operations.
Let the accepted failure model determine later controlled experiments.

## 5. File readiness

Analytics cares that every required check supports a ready decision. Operations
cares about a processing outcome for an upload that produced no data rows.
Product cares that a customer can distinguish usable input from input needing
attention. These concerns need not use the same status vocabulary.

The default exercise context permits delayed, repeated, and out-of-order replies.
Clarify what identifies the upload/check attempt and how required checks are
selected when the learner asks; negotiate any choice not stated in the request.
A replacement upload and a late reply about an earlier upload are plausible
stakeholder situations to discuss, not secret mandatory tests.

Do not inherit the worked CSV pipeline's schema or rejection policy. Let the
learner scope the format and simple validators. Discuss permanent failures,
corrections, and time expectations if proposed. Preserve accepted requirements
when reviewing evidence; surface omitted business outcomes retrospectively
without pretending an undisclosed rule was always part of the contract.

## 6. Publication

Customers need a usable, coherent published dataset, and operations needs an
explainable publication outcome. What a read includes, what a dataset consists
of, and what coexistence of versions means should emerge in the proposal.
Do not assume a particular storage layout, catalog, version ordering, or
publication protocol. Competing publishers and retries are in the request;
their exact semantics still need agreement.

The stakeholder can accept a small local demonstration with few artifacts and
publishers. Availability expectations during failure, artifact lifetime, and
recovery assumptions need explicit treatment. If a proposal equates availability
with an absolute promise despite permanent outages, ask it to make its claim
reviewable without supplying the solution.

After acceptance, let the learner encounter consequences within the agreed
environment. A proposal that simplifies a business need may be accepted for a
scoped experiment while its remaining gap is recorded. Final review must discuss
that gap against the original request. There is no single hidden correct design.

## Review record

For each exercise retain the request, clarifications, accepted proposal, known
risks, actual evidence, learner diagnosis, approved revisions, and retrospective.
Record hints supplied and whether a new scenario was an existing requirement,
a disclosed assumption, or an explicit scope change. Models and solutions should
be produced through the exercise, not handed out from this guide.
