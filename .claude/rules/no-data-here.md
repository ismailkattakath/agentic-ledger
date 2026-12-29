# No data here — where each ledger fact lives

Refines: `~/.claude/CLAUDE.md` § No data in any repository (the test, the Google homes, no
paths to data). Below is only what is specific to this repository.

| Fact | Its one home |
|---|---|
| Live status, what is held, verified or sent, due dates | the matter's Google Tasks list |
| Balances, schedules, documents, write-ups | the Drive data folders in `CLAUDE.md` § Where the data lives |
| Timed commitments | Google Calendar |
| Transactions and balances, per account | the **derived journal**, `$LEDGER_DRIVE_DIR/Ledger/main.beancount`, rebuilt from the statement files (ADR-0004). Never edited, so it holds no fact of its own |
| Category rules and per-transaction decisions | the Sheet tabs "Category rules" and "Review decisions" — never the journal, which is rebuilt from them (ADR-0004) |

- **Per-institution portal notes are procedure** (operator, 2026-12-28): a row in the
  sync-transactions tables reads the same for any customer of that bank, so it stays here.
  A figure, account detail or decision about the operator's own accounts does not.
- A worked example uses fabricated values (as `identity-data-handling.md` does for a SIN).
- `.gitleaks.toml` is the mechanical floor; it catches numbers, not prose — this rule is the rest.
