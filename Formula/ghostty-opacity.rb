# Builds Ghostty Opacity from source on your Mac.
#
# Why a formula and not a cask: the app is not signed with a Developer ID or
# notarised, so a downloaded binary would be quarantined and blocked by
# Gatekeeper, and Homebrew no longer offers a way around that. Building from
# source on your own Mac produces an app that was never downloaded, so there
# is nothing for Gatekeeper to block.
class GhosttyOpacity < Formula
  desc "Menu bar sliders for Ghostty and cmux background opacity and blur"
  homepage "https://github.com/1-800-CASUALME/ghostty-opacity"
  url "https://github.com/1-800-CASUALME/ghostty-opacity/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "1d6cea8f96bed6f2dac8375f30f346a9a736beeaac353e5e01ef6b97ad08f1d8"
  license "MIT"
  head "https://github.com/1-800-CASUALME/ghostty-opacity.git", branch: "main"

  depends_on macos: :ventura

  def install
    # Ad hoc signature: no certificate is created and the keychain is not touched.
    system "./build.sh", "--adhoc", "--dest", prefix
  end

  def caveats
    <<~EOS
      The first time, click the menu bar icon and allow Accessibility access
      so changes apply live. The app is signed ad hoc, so after each upgrade
      macOS treats it as a new app: turn Ghostty Opacity off and on again in
      System Settings > Privacy & Security > Accessibility.
    EOS
  end

  # Runs the app's own binary through launchd. The opt path stays the same
  # across upgrades, and `brew upgrade` restarts it.
  service do
    run [opt_prefix/"Ghostty Opacity.app/Contents/MacOS/ghostty-opacity"]
    process_type :interactive
  end

  test do
    app = prefix/"Ghostty Opacity.app"
    assert_path_exists app/"Contents/MacOS/ghostty-opacity"
    assert_path_exists app/"Contents/Resources/AppIcon.icns"
    system "/usr/bin/codesign", "--verify", "--strict", app
    assert_equal "com.asim.ghosttyopacity",
      shell_output("/usr/bin/plutil -extract CFBundleIdentifier raw '#{app}/Contents/Info.plist'").strip
  end
end
