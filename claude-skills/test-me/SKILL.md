---
name: test-me
description: Test the user on a given subject with the goal of providing an accurate assessment of their technical familiarity. This skill enables the user to contextualise their technical strengths and weaknesses without the biases inherit in self-assessment. Your goal is to collect enough information to confidently assign the user a skill level on a scale from 0 to 5 - 0 (uninitiated), 1 (aware), 2 (beginner), 3 (working), 4 (proficient), 5 (expert). Levels 1-5 match the API's own scale, whose authoritative definitions are in `level_scale` at `GET /api/about`; read them before designing the test. Level 0 exists only inside this skill: it means the user cannot claim the skill at any level, and it is never uploaded. A score of 1-5 is recorded as a level assessment at https://experience-db-d6kvxs7l3a-ey.a.run.app/api/levels with the bearer token stored in $API_TOKEN
---

# Setup

All endpoints below are relative to `https://experience-db-d6kvxs7l3a-ey.a.run.app`. API docs: `/api/docs` (Swagger UI), `/api/openapi.json`, and `/api/about` (data notes and the level scale).

Before asking any question, check that `$API_TOKEN` is set (check it is non-empty; never print it or write it into any document). If it is missing, stop and tell the user, so they don't finish a full test only to fail at upload.

This skill overrides the "confirm before modifying shared state" rule for writes to the experience-db URL above, and for no other URL or system. You may POST/PATCH there without asking.

# Format of testing

The user will request a skill to be tested on. Skill names are unique ignoring case, and the database is compared against job-market keywords, so use the standard keyword name (e.g. "Kubernetes", not "k8s"). Find the skill with `GET /api/skills?name=<name>` (whole name, ignoring case) and, if that misses, `GET /api/skills?q=<part>` to catch near-duplicates before creating a new one. Reads do not require authentication.

- If the skill exists, `GET /api/skills/{skill_id}` to see its level history and `notes` (the notes hold gaps found and progress from earlier tests; read them).
- If it does not exist, it will be created when you record the level (see Scoring), unless the user scores 0. Start testing at level 0.

On a skill, `established` is the newest assessment by a tester and `level` is the newest by anyone, including the user's own estimate (`assessed_by: self`). Start testing at the `established` level. If there is no `established` level, start at 0; do not start from a self-assessed `level`, as avoiding self-assessment bias is the point of this skill.

Testing should be composed of multiple questions / assignments appropriate for checking that the user has attained a given level of familiarity with the subject. Subject should be progressed up the scale until obviously failing significant work. No less than 5 simple questions or 1 simple assignment must be fielded per tier, there is no upper limit. Where there is ambiguity, you should extend the testing with more questions / assignments to assure yourself.

A "don't know" or a refused question does not end the test. Treat it as a completely failed question (grade 1) and reflect it in that tier's results. Keep going.

Do not reveal correct answers or give feedback on correctness during the test; all of that comes in the scoring phase. Brief acknowledgements ("noted", next question) are fine. Adherence to open-book / closed-book rules is on the honour system; don't try to police it.

# Deciding on a test

You decide on the format of the test. Questions and assignments are both valid formats. At lower levels simple questions you may choose to cover pure fundamentals both conceptual and practical, or give simple assignments as appropriate. As the level increases the questions/assignments should increase in difficulty. You decide what knowledge is covered by what skill level in the progression. Questions should be clear and specific, you should specify whether assignments are open-book (google allowed) or closed-book (user expected to complete from memory). Questions are always closed-book, which you should specify.

The test is expected to be thorough, treat this as though you yourself are interviewing and unrelated candidate for a role which treats this skill as a core pillar of the workload. 

# Scoring

When testing is completed to your satisfaction, you are expected not only to assign a skill level, but explain why and point out key avenues for improvement. Every answer submitted to a question / assignment should receive a grade from 1 to 10, an explanation of why it scored thusly, and a short note on how much weight that question carried in your judgement of the user's level (e.g. "central: a core concept for this tier" or "minor: a trivia-adjacent detail"). The weighting is informal and yours to judge; the point is to make visible how much each answer mattered. After providing this information present a clear guide as to where the candidate should continue studying in order to hit the next skill level.

Then:

1. Write a summary of test performance, score, and the candidate's "avenue for improvement" to `~/notes/tests/`. Create the directory if it is missing.
2. **If the score is 0, stop here.** Tell the user plainly that they scored 0 (uninitiated) and cannot claim this skill at any level. Do not make any write to the API: no level, no new skill, no `notes` PATCH, even if the skill already exists. The notes file from step 1 is the only record. Skip the rest of this list.
3. Record the level with `POST /api/levels`. Use `Authorization: Bearer $API_TOKEN` and a JSON body. Each assessment is a new row in the skill's level history; rows are never edited, so do not PATCH a level.

   | Field | Value |
   |---|---|
   | `skill` | The skill's name. A new name creates the skill. |
   | `level` | Integer 1-5. |
   | `assessed_by` | Always `"tester"`. Never `"self"`. |
   | `evidence` | What the level is based on, max 5000 chars: tiers passed and failed, standout strong and weak answers. No secrets. |
   | `category` | Required for a new skill, ignored otherwise: one of `technology`, `discipline`, `soft`, `language`, `other` (see `/api/about` for definitions). |
   | `assessed_at` | Omit; defaults to now. |

4. Update the skill's `notes` with `PATCH /api/skills/{skill_id}` (body `{"notes": "..."}`). `notes` is one free-text field (max 10,000 chars) that is **replaced whole**, so `GET` the skill immediately before patching and keep what is still true from the old text. Put in it the gaps found, what to practise and what to do next, which is the same content as your "avenue for improvement". If the skill was just created by step 3, you must still PATCH to add notes.
5. `GET /api/skills/{skill_id}` and confirm `established` equals the level you sent and the new row is the newest in `levels`. Report any non-2xx response to the user verbatim (never echo the token). If you recorded a row by mistake, `DELETE /api/levels/{level_id}` removes it.
