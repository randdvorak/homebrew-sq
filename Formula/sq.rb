# sq: Spotlight search in plain English (https://github.com/randdvorak/homebrew-sq)
#   brew install randdvorak/sq/sq
class Sq < Formula
  desc "Search Spotlight in plain English with an on-device fine-tuned model"
  homepage "https://github.com/randdvorak/homebrew-sq"
  url "https://github.com/randdvorak/homebrew-sq/releases/download/v0.1.1/sq-0.1.1-arm64-macos.tar.gz"
  version "0.1.1"
  sha256 "2bce4f8f337cda2c165de67cdf23d09748c9cda5a630d5cf0c96e63a19552fea"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    bin.install "sq"
    doc.install "README.md", "THIRD_PARTY_NOTICES.md", "licenses"
  end

  def caveats
    <<~EOS
      The first search downloads the model (about 1 GB, checksum-verified) to
        ~/Library/Application Support/sq/
      or run `sq --download-model` now.

      macOS hides Spotlight results from folders and disks sq hasn't been allowed to read.
      Run `sq --setup-permissions` once to answer the privacy prompts (Documents, Downloads,
      iCloud Drive, external and network disks) and to check Full Disk Access. With this
      build's ad-hoc signature, macOS asks again after each upgrade.
    EOS
  end

  test do
    assert_match "usage: sq", shell_output("#{bin}/sq --help")
  end
end
