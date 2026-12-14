# Execution protocol

## For every step

1. Append to the ticket: `- <date time> · stage 05 · action N step M: running · <command in short>`
2. Run it (agent machine) or give it to the owner (other machines): one step at a time, never a batch.
3. Read the result. Compare with what the plan expected.
4. Append the outcome: `done`, `failed` (with the error line) or `skipped` (with reason).
5. Only then move to the next step.

## Owner-run steps

- Give the command block and say exactly what to paste back (the last lines, or "ok" if no output is expected).
- If the owner reports an error, stop: do not suggest a different command on the spot unless it is read-only.
- Never ask for the sudo password or any secret in chat; the owner types it on their machine.

## Stop rules

Stop and report when:
- a command fails or prints something the plan did not expect;
- a step would need something not in the plan (new package, new file, more privileges);
- the machine state differs from what the analysis assumed.

Then offer: roll back this action (from the plan), roll back to the restore point, or go back to stage 04 to change the plan.

## Resume after interruption

If the last logged step is `running` without an outcome: run a read-only check that shows
whether the step took effect, log what you found, and agree the next move with the owner.
Never repeat a step blindly.
