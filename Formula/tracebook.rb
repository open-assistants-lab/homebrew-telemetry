# Homebrew formula template for tracebook.
#
# `packaging/build-release.sh` renders this into `Formula/tracebook.rb`, substituting the version,
# the archive name and its digest. It is deliberately a template: a committed formula with a
# guessed digest would either fail to install or install the wrong bytes.
#
# The tap is expected to be `open-assistants-lab/telemetry`, matching the sibling
# `open-assistants-lab/coding` tap that carries etti.
class Tracebook < Formula
  desc "Local operational diagnostics for coding agents"
  homepage "https://github.com/open-assistants-lab/homebrew-telemetry"
  version "0.3.0"
  license "MIT"

  # SQLite is statically linked, so every archive is target-specific: no universal binary. The Linux
  # build is static musl, so it carries no glibc floor and runs on any modern distribution.
  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    on_arm do
      url "https://github.com/open-assistants-lab/homebrew-telemetry/releases/download/v0.3.0/tracebook-0.3.0-7255cbe15dd4-macos-arm64.tar.gz"
      sha256 "0688d9f8a58c87e2460e8c4844fa800369c63e9017d9027fff412e5ed1fadd71"
    end
  end

  on_linux do
    depends_on arch: :x86_64
    on_intel do
      url "https://github.com/open-assistants-lab/homebrew-telemetry/releases/download/v0.3.0/tracebook-0.3.0-7255cbe15dd4-linux-amd64.tar.gz"
      sha256 "4cc237adb9a697c9abc038d4f02ca1bba554dc351232b983f8c6c5303d4ec74d"
    end
  end

  conflicts_with "runwatch", because: "both install `tracebook`"

  def install
    bin.install "tracebook"
    doc.install "README.txt", "NOTICE.txt"
  end

  # No `service` block on purpose. `brew services start tracebook` would run an always-on daemon,
  # which is a different product from a tool you start when you want to look at something. Start
  # it in a terminal with `tracebook serve` and stop it with ctrl-c.
  def caveats
    <<~EOS
      Start it yourself; there is no background service:

          tracebook serve

      It prints a one-time URL. Open it once to exchange the token for a cookie.
      Ingest on /v1/* is open on loopback; everything that returns stored data needs the token.

      Etti finds tracebook automatically through its advertisement file, so no flag or
      configuration is needed. With tracebook stopped, Etti simply sends nothing.

      Storage: $XDG_DATA_HOME/tracebook, else ~/.local/share/tracebook (28-day retention, plus a
      disk bound). On the first 0.3.0 `serve` start, an existing $XDG_DATA_HOME/runwatch (else
      ~/.local/share/runwatch) data folder moves once, byte for byte, to the sibling tracebook folder.
      `brew uninstall` does not delete it; remove that directory and, during the one-release bridge,
      the legacy sibling runwatch/advertise.json (which holds a copy of the token) to delete
      everything. Upgrade note: if runwatch 0.2.x is still installed, stop it and run
      `brew upgrade runwatch` first; a restarted 0.2.x binary cannot take the data-folder lock and
      can re-create a legacy store beside the tracebook store. There is no background service.

      Artifact metadata read-through needs Etti 0.1.12 or later and both flags — the bounded
      inspector, and the state directory it is allowed to read through that inspector:

          tracebook serve --etti-inspector /abs/path/to/etti --etti-state ~/.local/share/etti/w-<workspace-id>

      No account, no egress, no telemetry of its own. Not a sandbox: it runs as you.
    EOS
  end

  test do
    # Offline and isolated: a disposable data directory, no daemon, no network, no live store.
    ENV["HOME"] = testpath.to_s
    ENV["XDG_DATA_HOME"] = (testpath / "data").to_s
    system bin / "tracebook", "help"
    assert_match "tracebook 0.3.0", shell_output("#{bin}/tracebook --version")

    (testpath / "data").mkpath
    system bin / "tracebook", "sweep", "--data-dir", (testpath / "data").to_s
  end
end
