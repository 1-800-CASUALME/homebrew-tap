# Twin keeps a Mac and a Linux workstation in sync. This formula builds the Mac app and the
# `twin` command from source on your Mac.
#
# Why a formula and not a cask: Twin is not signed with a Developer ID or notarised. A cask
# downloads a prebuilt app, which macOS quarantines and Gatekeeper then blocks, and Homebrew no
# longer offers a way around that (it dropped --no-quarantine in 5.0). An app built on your own
# Mac was never downloaded, so there is nothing for Gatekeeper to block.
#
# The source of truth is packaging/homebrew/twin.rb in the Twin repo; CI builds and tests it
# there. This copy pins the Twin 0.2.0 release candidate by commit. After a release, replace it
# with homebrew/twin.rb from that release run's "packaging" artifact (it pins the tag).
class Twin < Formula
  desc "Keep a Mac and a Linux workstation in sync: Claude Code, repos, dotfiles"
  homepage "https://github.com/1-800-CASUALME/twin"
  url "https://github.com/1-800-CASUALME/twin/archive/2fba0f58d365dde0d08ed2ff7c735dcfc8974140.tar.gz"
  version "0.2.0"
  sha256 "67a16c346e7567b2ba42089311b45d3257110063077beb8f65d90e80ffc49227"
  license "MIT"
  head "https://github.com/1-800-CASUALME/twin.git", branch: "main"

  depends_on "rust" => :build
  depends_on macos: :sequoia
  # The Swift 6 toolchain comes with the Xcode Command Line Tools (xcode-select --install).

  def fetch
    system "cargo", "fetch", "--manifest-path", "core/Cargo.toml", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "core/twin")
    cd "mac" do
      system "swift", "build", *std_swift_args
      system "./build.sh", "--prebuilt", "--cli", bin/"twin", "--dest", prefix
    end
  end

  def caveats
    <<~EOS
      Twin.app is in #{opt_prefix}. Open it with:
        open #{opt_prefix}/Twin.app
      To find it in Spotlight and Launchpad, link it into Applications (if an
      older Twin.app from the DMG is there, move that to the Bin first):
        ln -s #{opt_prefix}/Twin.app /Applications/Twin.app
      The link follows upgrades. Install Twin on the Linux machine too, then
      open it on both and pair.

      Rust was installed to build Twin. If nothing else needs it,
      `brew autoremove` takes it away again.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/twin --version")
    app = prefix/"Twin.app"
    assert_path_exists app/"Contents/MacOS/Twin"
    assert_path_exists app/"Contents/MacOS/twin-cli"
    assert_path_exists app/"Contents/Resources/Twin.icns"
    system "/usr/bin/codesign", "--verify", "--strict", app
    assert_equal "com.asim.twin",
      shell_output("/usr/bin/plutil -extract CFBundleIdentifier raw '#{app}/Contents/Info.plist'").strip
    assert_match '"ev":"check"', shell_output("#{bin}/twin diagnose --local")
  end
end
