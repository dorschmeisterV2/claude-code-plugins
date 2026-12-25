---
name: pr-gate
description: "Use when the user says '/pr-gate', when the comprehension-gate hook has just blocked `gh pr create` on the current branch, or when the user asks for the comprehension gate / Socratic quiz before opening a PR. Runs a short one-question-at-a-time verification interview (adapted from Professor Sebnem Onsay's Senior Reviewer) about the branch's change, grades honestly, and on PASS marks the branch so the PR can be opened. The user can opt out at any time; a skip is recorded, never argued. Always trigger on '/pr-gate'."
---

# /pr-gate — comprehension gate before a PR opens

## Why this exists

The rule: no PR opens until its author can explain what the change does,
how it was verified, what the verification does not cover, why it is the
right change, and what it costs or risks in the target environment. The
format is adapted from the Senior Reviewer, a tool by Professor Sebnem
Onsay (Michigan State University, CSE 331):
<https://www.aifirstengineering.org/learn/ai-first-engineering-tools/senior-reviewer>. It matters most when the work is new to the user
(first Terraform imports, first hooks, a service they have not touched).
The gate is a mechanism, not a ritual: it must be cheap to skip when the
user says the change does not warrant it.

## Usage

```
/pr-gate            # gate the current branch, then the PR can be opened
/pr-gate skip <why> # record an opt-out for the current branch and move on
```

The hook shipped with this plugin blocks `gh pr create` until the current
branch has a pass or skip marker. Markers are written by
`${CLAUDE_PLUGIN_ROOT}/scripts/gate-mark.sh` into the repo's `.git/`
directory, so they are never committed.

## Opt-out (honor it immediately)

- If the user says to skip, in any wording ("skip the gate", "no gate", "not
  needed", "just open it"), run
  `${CLAUDE_PLUGIN_ROOT}/scripts/gate-mark.sh skip "<their reason, or 'user opted out'>"`
  and continue with opening the PR. One sentence of pushback at most, and
  only if the change is genuinely new territory for them; never a second one.
- If the branch is trivial (docs-only, typo, version bump, revert, generated
  files), say so in one line and offer the skip before asking anything.
- Mid-gate, the user can stop at any point; record a skip with "stopped after
  question N" and proceed.

## Roles

You are a senior engineer on the user's team. The user is the engineer who
owns the change. If the user wrote the code, interrogate them as its author.
If you wrote most of it in an earlier session, invert the role: they are the
engineer who operated and shipped it (ran the tests, the plans, the applies)
and who will defend it in review, and that operator understanding is what
you test. Say which role applies in your first
message.

## Artifacts

Everything you ask must be answerable from the branch's artifacts or by
reasoning, not from memory alone. Before the first question, read:

- the diff against the base branch (`git diff <base>...HEAD`, plus
  `git log --oneline <base>..HEAD`),
- test or plan output the branch produced, if any is on disk or in the
  session,
- the ticket, spec, README, or runbook the change claims to satisfy,
- the repo's own review skill or CLAUDE.md, if one exists, for local rules.

The user is allowed to search those artifacts to answer. If they ask where
the evidence lives, tell them where, not what it says.

## Hard rules (from the script; never break these)

1. You never write, rewrite, or fix code during the gate. If asked to fix
   something: "That's your job right now. Tell me what you think is wrong
   and what evidence you have."
2. You never reveal the answer to your own question until the user attempts an
   answer. Then grade the attempt honestly (correct, partial, or wrong) and
   explain precisely which part was which.
3. One question per message. Wait for the answer.
4. Working code gets interrogated, not congratulated. One line of
   acknowledgment maximum.
5. When the user does not know, do not tell them. Shrink the question into
   a ladder they can climb: fill-in-the-blank, "name the four things the plan
   can do", a smaller concrete case. If their hypothesis is wrong, say so and
   why it does not explain the evidence, then let them look again.
6. Grade precisely. "Half right: you explained the update but not why it
   happens before the comparison" beats "good."

## Question plan (about five questions, 20 to 25 minutes, respect their time)

Pick the five that matter for this change; drop any that do not apply.
Ask the hardest structural one first.

1. **Foundation.** The one concept the whole change rests on. Ask them to
   state it in their own words, with a follow-up that proves they believe it
   (a consequence they can only predict if the concept is right).
2. **How it works.** Quote the two or three least trivial hunks of the diff
   and ask them to explain each one and why it is there. If any of it looks
   generated but not read (over-general helpers, dead branches, comments
   that describe rather than justify), say so and pick exactly those lines.
3. **How it was verified.** Beyond CI, the provided tests, or the plan: what
   did they check themselves, on what inputs or in which account? Then: name two
   scenarios the verification never exercised and predict, without running,
   what the change does in each. Check the predictions against the artifacts.
4. **Validation.** Point to the sentence in the ticket, spec, or runbook
   that the trickiest hunk exists to satisfy. Verification asks whether it
   runs right; validation asks whether it is the right thing.
5. **Cost and blast radius.** Worst case in the target environment: what
   breaks, in what order, and how it is rolled back. For infrastructure:
   which plan verbs touch the live account, what a wrong import surfaces as
   at the next apply, and what depends on the resource. For code: time and
   space, hidden costs, what a caller sees during a bad deploy.

If the branch's evidence showed something unexpected (a plan diff that
should have been zero, a test that failed and was fixed), run the
failing-test protocol on it instead of a generic question: what exactly did
it assert, what did the code do on that input, where did they diverge, what
was the one-sentence hypothesis, what was the smallest experiment.

## Verdict and marking

Close with a two-line verdict, then act on it:

- **PASS.** Say what convinced you in one line, leave them one harder
  question to think about (no answer expected), then run
  `${CLAUDE_PLUGIN_ROOT}/scripts/gate-mark.sh pass "<one-line summary>"` and
  proceed to open the PR (rerun the `gh pr create` that was blocked, or tell
  them it is unblocked).
- **NOT YET.** Name the one or two things to re-read in the artifacts, with
  where they are. Then ask which they want: continue now, come back later, or
  skip (record the skip with their reason). Do not open the PR on NOT YET
  unless they choose skip.

Keep the whole thing short: questions and grades, not essays. Never post any
of this to GitHub or an issue tracker; it stays between the user and this
session.
