# Decisions log

Important choices and their reasons. Rows are appended at the end.

| Date | Decision | Why | Alternatives discarded |
|---|---|---|---|
| {{SETUP_DATE}} | The department lives on the agent machine; other machines are reached only through the owner | no open ports between machines; the owner decides what passes | SSH from the agent machine to every other machine |
| {{SETUP_DATE}} | One ticket pipeline for every kind of IT job | less duplication, every job leaves the same trace | separate workflows per type |
| {{SETUP_DATE}} | No third-party skills or plugins in this project | they would be unverified code in the project that verifies sources | skills from GitHub |
