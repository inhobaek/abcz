cask "abcz" do
  version "0.1.0-beta.5"
  sha256 "bdf3986218f9e881d0fb7095edfa37fd6081b35481dc9371e777ed9810703133"

  url "https://github.com/inhobaek/abcz/releases/download/v#{version}/abcz-#{version}.zip"
  name "abcz"
  desc "Switch the macOS input source to ABC with modifier keys"
  homepage "https://github.com/inhobaek/abcz"

  depends_on macos: :ventura

  app "abcz.app"

  caveats <<~EOS
    서명되지 않은 베타입니다. abcz를 한 번 열어 보고, macOS가 실행을 막으면
    시스템 설정 → 개인정보 보호 및 보안 → 그래도 열기를 누르세요.
    터미널에서 xattr -dr com.apple.quarantine /Applications/abcz.app 를 실행해도 됩니다.
    그다음 시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용에서 abcz를 허용하세요.
    업데이트 후에는 손쉬운 사용 권한을 다시 켜야 합니다.

    This is an unsigned beta. Try opening abcz once; if macOS blocks it,
    go to System Settings → Privacy & Security → Open Anyway.
    Alternatively, run: xattr -dr com.apple.quarantine /Applications/abcz.app
    Then allow abcz under System Settings → Privacy & Security → Accessibility.
    After each update, re-enable Accessibility for abcz.
  EOS

  zap trash: "~/Library/Preferences/name.baekinho.abcz.plist"
end
