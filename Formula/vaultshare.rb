class Vaultshare < Formula
  desc "Offline secret backup split into recovery shares"
  homepage "https://github.com/yacasper/vaultshare"
  url "https://github.com/yacasper/vaultshare/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "be6c752a1ecd41b4bbb937534b7d459605e1a3fc43f39519374e19261d870b6d"
  license all_of: ["Apache-2.0", "BSD-3-Clause", "MPL-2.0"]

  depends_on "go" => :build

  def install
    ldflags = "-s -w -X github.com/yacasper/vaultshare/internal/cli.version=v#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"vaultshare"), "./cmd/vaultshare"
    doc.install "GUIDE.md", "SECURITY.md", "THIRD_PARTY_LICENSES.txt"
  end

  test do
    assert_match "vaultshare v#{version}", shell_output("#{bin}/vaultshare version")

    (testpath/"secret").write "test secret"
    system bin/"vaultshare", "split", "--file", "secret", "-n", "3", "-k", "2", "-o", "out"
    system bin/"vaultshare", "combine", "-p", "out/payload.vsb",
           "-s", "out/share-1.vss", "-s", "out/share-3.vss", "-o", "restored"
    assert_equal "test secret", (testpath/"restored").read
  end
end
