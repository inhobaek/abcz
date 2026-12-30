cask "abcz" do
  version "0.1.0-beta.4"
  sha256 "9c15bfe4ce0f7ebbba7f0daf3f7d22bcfdc8db928ae9497a1890005585d6f527"

  url "https://github.com/inhobaek/abcz/releases/download/v#{version}/abcz-#{version}.zip"
  name "abcz"
  desc "Switch the macOS input source to ABC with modifier keys"
  homepage "https://github.com/inhobaek/abcz"

  depends_on macos: :ventura

  app "abcz.app"

  caveats <<~EOS
    서명되지 않은 베타입니다. macOS가 실행을 막으면 Finder에서 abcz.app을 우클릭한 뒤 열기를 선택하거나,
    터미널에서 xattr -dr com.apple.quarantine /Applications/abcz.app 를 실행하세요.
    그다음 시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용에서 abcz를 허용하세요.
    업데이트 후에는 손쉬운 사용 권한을 다시 켜야 합니다.

    This is an unsigned beta. If macOS blocks launch, right-click abcz.app in Finder and choose Open,
    or run: xattr -dr com.apple.quarantine /Applications/abcz.app
    Then allow abcz under System Settings → Privacy & Security → Accessibility.
    After each update, re-enable Accessibility for abcz.
  EOS

  zap trash: "~/Library/Preferences/name.baekinho.abcz.plist"
end
