# agentic-ledger

[![ci](https://github.com/ismailkattakath/agentic-ledger/actions/workflows/ci.yml/badge.svg)](https://github.com/ismailkattakath/agentic-ledger/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/github/license/ismailkattakath/agentic-ledger)](LICENSE)
[![Nix flake](https://img.shields.io/badge/Nix-flake-5277C3.svg?logo=nixos&logoColor=white)](flake.nix)

A Claude Code project for personal financial affairs: tax, lenders, document packages, read-only on every portal

## Background

It reads the tax authority's portal (CRA) and each lender's own screens, proves every document
before it counts, and ticks the checklist from hard evidence. A sibling of
[`agentic-nomad`](https://github.com/ismailkattakath/agentic-nomad), which does the same for travel.

**This repository holds procedures. It holds no documents, balances or account numbers.**
Those live in the operator's Google Drive, reached through `$LEDGER_DRIVE_DIR`.

**The gate.** Banking is read-only: no payment, transfer or settings change on any portal. The
operator authenticates every sign-in; the agent never types a credential. Anything outward
(sending a document, replying, paying) is the operator's decision.

## Install

You need [Nix](https://nixos.org/download) with flakes and [direnv](https://direnv.net).

```bash
gh repo clone ismailkattakath/agentic-ledger && cd agentic-ledger
echo 'export LEDGER_DRIVE_DIR="<your finance folder in Drive for Desktop>"' > .envrc.local
direnv allow                 # .envrc sources the gitignored .envrc.local; or: nix develop
nix flake check              # formatting, toolchain-complete and an offline project-gate
```

## Usage

Run `claude` in the checkout and ask for the task, e.g. *"read my CRA account"*. Each task is a
skill in [`.claude/skills/`](.claude/skills/); the rules every skill obeys are in
[`.claude/rules/`](.claude/rules/), short, and each one is there because something went wrong once.

| Read | For |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | the architecture, the gate, where the data lives and the commands |
| [`docs/adr/`](docs/adr/) | every tool choice and what it beat, and the operating model |

## Contributing

See the [contributing guide](https://github.com/ismailkattakath/.github/blob/main/.github/CONTRIBUTING.md)
and the [Code of Conduct](https://github.com/ismailkattakath/.github/blob/main/.github/CODE_OF_CONDUCT.md).
Report security issues privately, as the [security policy](https://github.com/ismailkattakath/.github/blob/main/.github/SECURITY.md)
describes.

## License

[MIT](LICENSE) © 2026 Ismail Kattakath
