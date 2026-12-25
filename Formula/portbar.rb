class Portbar < Formula
  desc "See and stop the ports your projects listen on"
  homepage "https://github.com/iiy9/portbar"
  url "https://github.com/iiy9/portbar/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "810aa41ef6c9608f8075c6abb13e7abd0cc18512c49042c1822bb3ef077057a5"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    system "./build.sh"
    prefix.install "build/Portbar.app"
    inreplace "portbar", "@APP@", opt_prefix/"Portbar.app"
    bin.install "portbar"
  end

  def caveats
    <<~EOS
      To put Portbar in /Applications and open it, run:
        portbar
      Run it again after each upgrade.
    EOS
  end

  test do
    assert_match "Usage", shell_output("#{bin}/portbar help 2>&1", 1)
  end
end
