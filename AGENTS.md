# Project rules — AW OLAP

## Struggle log (important)

`reasoning/struggles.md` is the append-only record of modelling problems.

- Whenever a design question, dead end, or uncertainty comes up, append an entry immediately: date, process, status `open`, what is confusing, the options considered, and why each option might not work.
- When the question is resolved, append a `Resolution:` block to that entry. Do not rewrite the earlier text.
- Never delete, reorder, or rewrite past entries — even if `reasoning/*.md` or `todo.md` are reorganised or overwritten.
- Record uncertainty as it is. Do not invent a neat conclusion, and do not retroactively make the process look linear.
- `todo.md` is the live view (open issues, resolved issues). `reasoning/` holds the per-process design docs. `reasoning/struggles.md` is the history that survives both.

## To-do list

- Keep `todo.md` current without being asked: new issue, resolved issue, process started, process finished, process on hold, process in doubt.
- After any of those, say what changed in one line.
- Ask before moving a process between groups if it is not obvious which group it belongs to.

## Git

- When a business process is finished — grain declared, dimensions and facts built and verified, reasoning doc and `todo.md` updated — tell the user it is finished and ask whether to commit.
- Only commit after a yes. Keep the commit scoped to that process: `scripts/build_aw_olap.sql`, `todo.md`, `reasoning/`.
- Never stage `node_modules/`, `data/`, `db/`, or anything under `tmp/`.
- Never push without a separate explicit yes — a push is outbound and not silently reversible.

## Flags

- `look for this later` marks a note that should be revisited. Use that exact phrase in the note.
- In `todo.md`, flagged items live under `## Look for later`.
- When the user asks for the look-for-later items, list every note carrying that flag across `reasoning/` and `todo.md`, each with the open question and the current choice.

## Writing

- Summarise the user's reasoning into short bullet points.
- Do not add, conclude, or invent anything beyond what the user said. Do not tidy their thinking into a conclusion.
- Never use em dashes. Use commas, colons, or full stops.

## Checks

- After building or rebuilding a table, run a check and report it: row count, distinct key count, null counts for every dimension key, and date orphans when date keys are involved.
- Report it as a small table, not as prose.

## Layout

- `todo.md` — current work, done items, open and resolved issues.
- `reasoning/<process>.md` — design decisions, sources, column lists for a process.
- `reasoning/struggles.md` — append-only struggle log.
