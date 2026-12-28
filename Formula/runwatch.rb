# Homebrew compatibility package for runwatch -> tracebook (kept for one release).
#
# Revision 1 installs the tracebook binary directly from the same published 0.3.0 archive
# instead of depending on the tracebook formula. That keeps `etti` 0.1.24's
# `depends_on "open-assistants-lab/telemetry/runwatch"` and existing runwatch 0.2.0 kegs
# working with formula-only trust for `runwatch` (loading a separate tracebook formula would
# be refused from an untrusted tap). It conflicts with the tracebook formula both ways.
class Runwatch < Formula
  desc "Compatibility package for tracebook (formerly runwatch)"
  homepage "https://github.com/open-assistants-lab/homebrew-telemetry"
  version "0.3.0"
  license "MIT"
  revision 1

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

  conflicts_with "tracebook", because: "both install `tracebook`"

  def install
    bin.install "tracebook"
    doc.install "README.txt", "NOTICE.txt"
  end

  def caveats
    <<~EOS
      runwatch was renamed to tracebook in 0.3.0. `brew upgrade runwatch` installs this
      one-release compatibility package, which installs the `tracebook` binary from the
      tracebook 0.3.0 archive (the same bytes as the `tracebook` formula). It has no dependency
      on the `tracebook` formula, so trusting only this formula is enough; it conflicts with
      the `tracebook` formula, which cannot be installed beside it.

      Upgrade note: stop any running 0.2.x runwatch process before the first `tracebook serve`.
      On that first 0.3.0 `serve`, an existing $XDG_DATA_HOME/runwatch (else
      ~/.local/share/runwatch) data folder moves once, byte for byte, to the sibling tracebook
      folder. A restarted 0.2.x binary can re-create a legacy store beside the tracebook store.

      Use `tracebook serve` and the `tracebook` commands from now on. This package and the legacy
      `runwatch` names are removed one release after 0.3.0.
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
