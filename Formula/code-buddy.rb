# Homebrew formula for the tree that code-buddy's
# .github/workflows/release.yml publishes. version, sha256 and the tag in
# url are written by this repo's .github/workflows/cask.yml; do not edit
# them by hand.

class CodeBuddy < Formula
  desc "Working discipline for a coding agent, installed into a repo"
  homepage "https://github.com/leok7v/code-buddy"
  url "https://github.com/leok7v/code-buddy/releases/download/v261211.1017/code-buddy.tar.gz"
  version "261211.1017"
  sha256 "826b14ed1cf0aff0379d1b0d944529a9f5432e22616c01b0898b95bf8aa2494a"
  license "MIT"

  livecheck do
    url :url
    strategy :github_latest
  end

  uses_from_macos "python"

  # bin/buddy runs on Python 3.9 or newer and imports only the standard
  # library, so the python3 on the PATH serves; no Homebrew Python is
  # pulled in. The archive has one top directory, which Homebrew enters.
  def install
    libexec.install Dir["*"]
    (bin/"buddy").write <<~SH
      #!/bin/sh
      exec python3 "#{libexec}/bin/buddy" "$@"
    SH
  end

  test do
    assert_match "generated", shell_output("#{bin}/buddy --version")
    system "git", "init", "-q", testpath/"repo"
    cd testpath/"repo" do
      system bin/"buddy", "install"
      assert_path_exists testpath/"repo/AGENT.md"
      assert_path_exists testpath/"repo/.soul/skills.md"
    end
  end
end
