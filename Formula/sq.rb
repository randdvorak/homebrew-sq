# sq: Spotlight search in plain English (https://github.com/randdvorak/homebrew-sq)
#   brew install randdvorak/sq/sq
class Sq < Formula
  desc "Search Spotlight in plain English with an on-device fine-tuned model"
  homepage "https://github.com/randdvorak/homebrew-sq"
  url "https://github.com/randdvorak/homebrew-sq/releases/download/v0.1.6/sq-0.1.6-arm64-macos.tar.gz"
  sha256 "c47757432ab654d5c313e736e466470615634d4f021dda071bdd5cc7af30b342"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    libexec.install "sq", "mlx.metallib"
    bin.install_symlink libexec/"sq"
    doc.install "README.md", "THIRD_PARTY_NOTICES.md", "licenses"
  end

  def caveats
    <<~EOS
      The first search (and the first after an upgrade that changes the model) downloads
      the model (about 900 MB, checksum-verified) to
        ~/Library/Application Support/sq/
      or run `sq --download-model` now.

      macOS hides Spotlight results from folders and disks sq hasn't been allowed to read.
      Run `sq --setup-permissions` once to answer the privacy prompts (Documents, Downloads,
      iCloud Drive, Photos, Music/TV libraries, external and network disks) and to check
      Full Disk Access. Photo and video searches also look in your Photos library, including
      what's in the pictures ("photos of cats"), and mail searches ask Mail by date, sender and
      subject. macOS asks once to let sq control Photos and Mail, which are opened if they
      aren't running. With this
      build's ad-hoc signature, macOS asks again after each upgrade.
    EOS
  end

  test do
    assert_match "usage: sq", shell_output("#{bin}/sq --help")
  end
end
