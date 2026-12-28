# Homebrew transition stub for runwatch -> tracebook (kept for one release).
#
# `packaging/build-release.sh` renders this into `Formula/runwatch.rb` with the same version,
# archive names and digests as `tracebook`. The stub exists so that `etti` 0.1.24's
# `depends_on "open-assistants-lab/telemetry/runwatch"` and installed runwatch 0.2.0 kegs keep
# working through `brew upgrade`; it installs no `runwatch` binary.
class Runwatch < Formula
  desc "Transition stub for tracebook (formerly runwatch)"
  homepage "https://github.com/open-assistants-lab/homebrew-telemetry"
  version "0.3.0"
  license "MIT"

  depends_on "open-assistants-lab/telemetry/tracebook"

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

  def install
    # Transition stub: install no binary; tracebook owns bin/tracebook.
    doc.install "README.txt"
  end

  def caveats
    <<~EOS
      runwatch was renamed to tracebook in 0.3.0. `brew upgrade runwatch` installs this
      one-release transition stub and `tracebook`; it installs no runwatch binary and depends on
      tracebook, so `etti` 0.1.24 and existing runwatch installs keep working.

      Upgrade note: stop any running 0.2.x runwatch process before the first `tracebook serve`.
      On that first 0.3.0 `serve`, an existing $XDG_DATA_HOME/runwatch (else
      ~/.local/share/runwatch) data folder moves once, byte for byte, to the sibling tracebook
      folder. A restarted 0.2.x binary can re-create a legacy store beside the tracebook store.

      Use `tracebook serve` and the `tracebook` commands from now on. This stub and the legacy
      `runwatch` names are removed one release after 0.3.0.
    EOS
  end

  test do
    system formula_opt_bin("tracebook")/"tracebook", "--version"
  end
end
