# open-assistants-lab/homebrew-telemetry

Agent diagnosis for coding runs, installed with Homebrew.

```bash
brew install open-assistants-lab/telemetry/tracebook
tracebook serve
```

Already have runwatch 0.2.0 (with or without `etti`)? Upgrade it with `brew upgrade runwatch`: it
replaces the 0.2.0 keg with the 0.3.0 compatibility package (revision 1), which installs the
`tracebook` binary directly from the same 0.3.0 archive, and removes `bin/runwatch`. Trusting only
`open-assistants-lab/telemetry/runwatch` is enough; whole-tap trust is not required. Do not run
`brew install tracebook` beside an installed runwatch 0.2.0 keg; that leaves `bin/runwatch` in place.

## tracebook — renamed from runwatch in 0.3.0

The product, the formula and the binary are `tracebook` from 0.3.0, with a one-release bridge for
`runwatch` and for installed Etti builds. `Formula/runwatch.rb` stays for one release as a
compatibility package (revision 1): it installs the same `tracebook` binary from the 0.3.0 archive,
has no dependency on the `tracebook` formula, and conflicts with `tracebook` both ways. It keeps
`etti` 0.1.24's `depends_on "open-assistants-lab/telemetry/runwatch"` and formula-only trust working.
`formula_renames.json` stays `{"odograph": "runwatch"}`; the live compatibility package is not also
declared an old name of `tracebook`.

**Upgrade note: stop runwatch and run `brew upgrade runwatch` first; the data folder moves once.**
Stop any running runwatch before the first `tracebook serve`. On that first 0.3.0 `serve` start, an
existing `$XDG_DATA_HOME/runwatch` (else `~/.local/share/runwatch`) data folder moves once, byte for
byte, to `$XDG_DATA_HOME/tracebook` (else `~/.local/share/tracebook`); every byte is preserved. A
restarted 0.2.x process can re-create a legacy store beside the tracebook store, which the next
`serve` start refuses by name.

| contract value | 0.3.0 |
|---|---|
| formula, binary | `tracebook` (formula `runwatch` is a one-release compatibility package installing `tracebook`) |
| data directory | `$XDG_DATA_HOME/tracebook`, else `~/.local/share/tracebook` (file name stays `advertise.json`) |
| advertisement schema | `tracebook.advertise.v1`; dual-writes `runwatch.advertise.v1` |
| credential header, cookie | `x-tracebook-token` (legacy `x-runwatch-token` accepted for one release), `tracebook_session` |
| content consents | `tracebook-content-1` (legacy `runwatch-content-1` accepted for one release); `runwatch-content-2` is cut |
| inspect temp prefix | `tracebook-inspect-` |
| environment | `TRACEBOOK_ENGINE`, `TRACEBOOK_DATA_DIR`, `TRACEBOOK_RELEASE_TARGET_DIR` (`RUNWATCH_*` accepted with a warning) |

HTTP route paths are unchanged, so an OTLP sender keeps working without a change.

## tracebook

A coding agent runs, stalls or fails. tracebook records **what it actually did** — phases, timings,
outcomes, failure reasons, context accounting — so "why did that run fail?" has an answer after the
fact instead of a scrollback.

Not telemetry for your services: it answers a fixed list of agent questions (why it failed, where the
time went, how close to the context budget, which tool call ended uncertain, what was lost), with a
web UI and a CLI over the same typed API. **One query engine and no SQL**, so the typed commands are
the whole surface and a question no typed answer covers is reported as a gap rather than answered with
a query you invented. `tracebook query failures` lists only runs that did not complete successfully.

It listens on OTLP because that is what the agent already speaks — the transport is the input, not
the point. Reads of Etti's canonical store go through Etti's own bounded `etti inspect` protocol;
tracebook never opens that file.

Etti finds it automatically through an advertisement file, so no configuration is needed, and Etti
keeps working with tracebook absent, stopped or full.

- Data: `$XDG_DATA_HOME/tracebook`, else `~/.local/share/tracebook` (28-day retention plus a disk
  bound; 0600 token, 0700 directory)
- Delete everything: remove that directory and, during the one-release bridge, the legacy sibling
  `runwatch/advertise.json` (which holds a copy of the token; a clean stop withdraws it). `brew
  uninstall` does not.
- Start it yourself: `tracebook serve`. There is no background service.
- `tracebook version` (also `--version`, `-V`) prints `tracebook 0.3.0`.
- Legacy `content/` from 0.1.x/0.2.0 is reported by `query health` (`legacy_content_bytes`) and
  removed only by `tracebook purge-content --all`.

## Content is read-through only

Operational records hold phases, timings, outcomes and counts — never prompts or output. The stored
content lane was cut in 0.3.0: no prompts, model output, tool arguments, reasoning or receipts are
stored here. With an explicit content grant a source is read through the bounded `etti inspect`
helper under `tracebook-content-1` and nothing is retained; reasoning read-through needs its own
explicit grant:

```bash
tracebook serve --etti-inspector /abs/path/etti --etti-state ~/.local/share/etti/w-<workspace-id> \
                --allow-content <name>
```

`--content-store`, `tracebook content ...` and `tracebook query content <id>` are refused by name.
Anyone with local access to the store or its token can read the operational record — trusted same-UID
development, not a sandbox.

## Platforms

macOS arm64 and Linux x86_64 (static musl, no glibc floor; Linux declares `depends_on arch: :x86_64`
and Linux arm64 is not supported). Each release archive is target-specific because SQLite is compiled
in; there is no universal binary. **Linux Homebrew was not tested** in a throwaway Linuxbrew; the
formula set was proved in a throwaway Homebrew on macOS arm64 and the Linux archive on Ubuntu 26.04.

0.3.0 archives, built from tag `v0.3.0` (`7255cbe`) in one checkout:

| target | archive | bytes | sha256 |
|---|---|---|---|
| macOS arm64 | `tracebook-0.3.0-7255cbe15dd4-macos-arm64.tar.gz` | 2,286,204 | `0688d9f8a58c87e2460e8c4844fa800369c63e9017d9027fff412e5ed1fadd71` |
| Linux x86_64 (static musl) | `tracebook-0.3.0-7255cbe15dd4-linux-amd64.tar.gz` | 2,255,001 | `4cc237adb9a697c9abc038d4f02ca1bba554dc351232b983f8c6c5303d4ec74d` |

The formula's version, archive names and SHA-256 digests are always the built ones, generated from
the project's `packaging/` directory and checked after upload — no digest is ever hand-edited. The
caveat prose may be corrected after render without touching the archives; the archives behind these
digests are exactly the bytes that were built and run-verified.
