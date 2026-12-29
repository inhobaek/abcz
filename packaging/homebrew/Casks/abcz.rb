cask "abcz" do
  version "1.0.0"
  # Draft only: replace this value with the SHA-256 of the published release ZIP.
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/inhobaek/abcz/releases/download/v#{version}/abcz-#{version}.zip"
  name "abcz"
  desc "Switch the macOS input source to ABC with modifier keys"
  homepage "https://github.com/inhobaek/abcz"

  depends_on macos: ">= :ventura"

  app "abcz.app"

  caveats <<~EOS
    abcz needs Accessibility permission to observe modifier keys.
    Open System Settings → Privacy & Security → Accessibility and enable abcz.
  EOS

  zap trash: "~/Library/Preferences/name.baekinho.abcz.plist"
end
