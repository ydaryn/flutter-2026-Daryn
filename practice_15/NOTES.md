# Practice 15 — Interview Day · Notes

> Lines marked **⟨fill⟩** need something only I can do: a timer, a classmate, a phone, a real person's answer.
> Commit after each level, not at the end. That is half of Level 1.

## Level 1 · Ninety seconds on my GitHub

### What a reviewer concludes from my history (written before fixing anything)

`git log` of `flutter-2026-Daryn` (14 commits):

```
2026-10-01  Initial commit, commit
2026-10-08  Add Practice 5 contacts screen
            — four weeks with nothing —
2026-11-05  Pr9
2026-11-12  pr10
2026-11-21  pr11
2026-12-03  pr12
2026-12-04  pr13, Fix practice 13 repository structure
2026-12-10  2nd lab
2026-12-13  Practice 14: gitignore, Practice 14: Ship It 1.0.1+2, release, lab2 new
```

A reviewer sees **one push per practice**, a four-week gap in October, and messages like `commit` and `pr13` that say nothing.
Practices 5–8 are missing from the tree. The whole Lab 2 (51 tests, seven screens) arrived as one commit, `lab2 new`, on the day of the defence.
Conclusion they would draw: "works in bursts before deadlines; I cannot see how they build things".
What I do about it: I can't rewrite history, so the plan is written into the Lab 2 README as **Decisions**. This practice is committed level by level, and the next repository gets one commit per finished feature with a message that names it.

### Checks on the repository (Practice 14 command)

```
$ git log --all --diff-filter=A --name-only | grep -e jks -e key.properties
Wishly_lab02/android/key.properties.example
practice_14/android/key.properties.example
```
Only the `.example` files, no keystore, no real `key.properties`, no `build/` ever committed.

### Ninety seconds on my own profile (private window, timer)

- Saw: ⟨fill⟩
- Did not see: ⟨fill: e.g. photo? bio? pinned repos? a README with a screenshot above the fold?⟩
- First thing I fixed: ⟨fill⟩

### Ninety seconds on a classmate's profile: ⟨fill: name / github⟩

- Saw / did not see: ⟨fill⟩
- What I told them, in three sentences: ⟨fill: "The first thing I'd ask you is …"⟩

## Level 2 · CV

- CV: `docs/cv.pdf` ⟨or: private link ______⟩ (source: `docs/cv.md`)
- Person who hires developers, ⟨fill: who⟩, first question: ⟨fill⟩
- Person who does not, ⟨fill: who⟩, first question: ⟨fill⟩
- Random-word test (picked: ⟨fill⟩): could I talk five minutes with a file open? ⟨yes/no → moved to "learning"⟩

## Level 3 · Twenty questions

- Answers in `INTERVIEW.md`, written before opening the slides, then checked.
- Pair practice with ⟨fill: name⟩, 10 rounds each. Starred: ⟨fill: question numbers⟩
- Recording notes: in `INTERVIEW.md`, Part 3.

## Level 4 · Three warm-ups (20 minutes each, timer on)

Code: `warmups/`. Each folder is committed at the twenty-minute mark, in whatever state it was.

| Warm-up | Got to (in 20 min) | Stalled on | What I say at minute 18 |
|---|---|---|---|
| 1 · counter, two screens | ⟨fill⟩ | ⟨fill⟩ | "I'd add a test that both screens show the same count. Want me to start?" |
| 2 · four-state list | ⟨fill⟩ | ⟨fill⟩ | "I'd extract the state into a sealed class and test the model with the fake. Want me to start?" |
| 3 · form + validators | ⟨fill⟩ | ⟨fill⟩ | "The rules are plain functions, so I'd test them without widgets. Want me to start?" |

### Warm-up 2, twice

| Attempt | Date | Minutes to a working list with all four states | Plan out in the first two minutes? |
|---|---|---|---|
| 1 · `warmup_2_list/` | ⟨fill⟩ | ⟨fill⟩ | ⟨fill⟩ |
| 2 · `warmup_2_list_again/` (two days later, without looking) | ⟨fill⟩ | ⟨fill⟩ | ⟨fill⟩ |

**Difference: ⟨fill⟩ minutes.** That number is the practice working.

## Level 5 · Stories

In `INTERVIEW.md`, Part 2. Told to the group: ⟨fill: which story, time in seconds⟩
