# 1-800-CASUALME/tap

Homebrew formulae for small macOS tools by 1-800-CASUALME.

| Formula | What it is |
|---|---|
| [`ghostty-opacity`](Formula/ghostty-opacity.rb) | Menu bar sliders for Ghostty and cmux background opacity and blur. [Source](https://github.com/1-800-CASUALME/ghostty-opacity) |
| [`twin`](Formula/twin.rb) | Keeps a Mac and a Linux workstation in sync: Claude Code sessions, repos, dotfiles, shell history, tmux. Builds Twin.app and the `twin` command. [Source](https://github.com/1-800-CASUALME/twin) |

## Install

```bash
brew install 1-800-CASUALME/tap/ghostty-opacity
brew install 1-800-CASUALME/tap/twin
```

Installing by the full name trusts that one formula only (Homebrew's
[tap trust](https://docs.brew.sh/Tap-Trust)). To review or remove trust later:
`brew trust --json=v1` and, for example, `brew untrust --formula 1-800-CASUALME/tap/ghostty-opacity`.

## Why formulae build from source

These apps are not signed with an Apple Developer ID or notarised. A cask that
downloads a prebuilt app would be quarantined and blocked by Gatekeeper, and
Homebrew no longer offers a way to skip that. A formula builds the app on your
own Mac with the Xcode Command Line Tools instead, so nothing downloaded ever
runs. You can read every line it builds from.
