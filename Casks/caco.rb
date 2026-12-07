# This repository is its own tap:
#   brew tap mythofmeat/caco https://github.com/mythofmeat/caco
#   brew install --cask mythofmeat/caco/caco
# The release workflow's `cask` job rewrites version and sha256 after it has
# uploaded the zip, so this file always names the newest published release.
cask "caco" do
  version "4.6.4"
  sha256 "8f679b1ccb9d70c7d633d7eb8d487689aa5f3e05b42648467b555d1f272c0b40"

  url "https://github.com/mythofmeat/caco/releases/download/v#{version}/caco-#{version}-macos-arm64.zip"
  name "Caco"
  desc "Doom WAD library manager"
  homepage "https://github.com/mythofmeat/caco"

  depends_on arch: :arm64
  depends_on :macos

  app "Caco.app"
  # The real binary, not the bundle's PATH-extending wrapper: a terminal already
  # has Homebrew on PATH, and the wrapper finds caco-bin beside $0, which is this
  # symlink's directory rather than the bundle's.
  binary "#{appdir}/Caco.app/Contents/MacOS/caco-bin", target: "caco"

  # The bundle is signed ad hoc, not notarised, so Gatekeeper refuses to open a
  # quarantined copy. Steps take {{appdir}}, not Ruby interpolation, and run
  # sandboxed: the app is the only thing xattr may write.
  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "{{appdir}}/Caco.app"],
        writable_paths: ["Caco.app"],
        writable_base:  :appdir
  end

  zap trash: [
    "~/Library/Application Support/caco",
    "~/Library/Caches/caco",
  ]
end
