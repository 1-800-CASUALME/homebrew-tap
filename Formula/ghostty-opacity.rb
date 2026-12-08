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
  url "https://github.com/1-800-CASUALME/ghostty-opacity/archive/8d47f225695d2511c13ba2225c674f6e9213ab66.tar.gz"
  version "1.1.0"
  sha256 "7eeb6367c36de27969b571d53f12a82e23b7051e34374ecd11b51289d2a471da"
  license "MIT"
  head "https://github.com/1-800-CASUALME/ghostty-opacity.git", branch: "main"

  depends_on macos: :ventura

  def install
    # Ad hoc signature: no certificate is created and the keychain is not touched.
    system "./build.sh", "--adhoc", "--dest", prefix

    # `ghostty-opacity` opens the app through the stable opt path.
    (bin/"ghostty-opacity").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/Ghostty Opacity.app"
    SH
  end

  def caveats
    <<~EOS
      Start it (it lives in the menu bar, with no Dock icon):
        ghostty-opacity

      The first time, click the menu bar icon and allow Accessibility access
      so changes apply live. The app is signed ad hoc, so after each
      `brew upgrade` macOS treats it as a new app: switch Ghostty Opacity off
      and on again in System Settings > Privacy & Security > Accessibility.
    EOS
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
