<p align="center">
  <img src="Assets/menubar/04e3a3-brand.svg" width="96" height="96" alt="abcz 키캡 아이콘">
</p>

<h1 align="center">abcz</h1>

<p align="center">
  <code>ㅣㄴ</code> 말고 <code>ls</code>.<br>
  키 하나로 ABC로 돌아오세요.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2013%2B-black?logo=apple&logoColor=white" alt="macOS 13 이상">
  <img src="https://img.shields.io/badge/language-Swift-F05138?logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/app-menu%20bar-blue" alt="메뉴 막대 앱">
</p>

<p align="center">abcz · “에이비씨지”</p>

<p align="center">MIT 라이선스 오픈 소스</p>

터미널에 `ls`를 쳤는데 `ㅣㄴ`이 찍히고, vim에서 `dd`를 눌렀는데 `ㅇㅇ`이 입력됩니다. **abcz**를 쓰면 Command, Option, Control, Shift, Fn 가운데 고른 키를 잠시 누르고 있거나 두 개를 함께 누르기만 하면 입력 소스가 ABC로 바뀝니다. 지금 한/영 상태가 어떤지 확인하지 않아도 됩니다.

abcz는 항상 ABC만 선택합니다. 한/영을 번갈아 바꾸는 토글이 아닙니다.

macOS 13 Ventura 이상 · 메뉴 막대 앱

## 기능

입력 소스는 신경 쓰지 말고 명령에 집중하세요.

### 잠시 누르면 ABC

고른 특수키 하나를 정해 둔 시간 동안 누르고 있으면 ABC로 바뀝니다. 시간은 0.5초에서 5.0초까지 0.1초 단위로 정할 수 있고, 기본값은 1.0초입니다. 그 전에 손을 떼면 전환되지 않습니다.

### 두 개를 함께 누르면 바로

고른 특수키 가운데 서로 다른 두 개를 동시에 누르면 기다리지 않고 바로 ABC로 바뀝니다.

### 쓸 키만 고르기

Command, Option, Control, Shift, Fn 가운데 쓸 키만 켜 두세요. 길게 누르기와 함께 누르기도 각각 켜고 끌 수 있습니다. 바꾼 설정은 바로 적용되고, 앱을 다시 실행해도 그대로 남아 있습니다.

### 단축키는 그대로, 메뉴 막대에 작게

Dock에 아이콘이 생기지 않는 네이티브 Swift 메뉴 막대 앱입니다. 원래 쓰던 단축키 입력은 바꾸지 않습니다. 권한이나 입력 소스에 문제가 생기면 메뉴 막대 키캡이 `!`로 바뀌어 알려 줍니다.

### ₩ 말고 백쿼트

한글로 입력하는 중에도 백쿼트 키를 누르면 `₩` 대신 `` ` ``가 입력되게 할 수 있습니다. 설정에서 켜는 옵션이고, 처음에는 꺼져 있습니다.

## 설치

### Homebrew 베타

서명되지 않은 베타입니다. 저장소 이름이 `homebrew-`로 시작하지 않으므로 tap할 때 URL을 함께 적습니다. Homebrew 6부터는 서드파티 cask를 전체 이름으로 설치해야 합니다.

```bash
brew tap inhobaek/abcz https://github.com/inhobaek/abcz
brew install --cask inhobaek/abcz/abcz
```

처음 실행이 막히면 [설치했는데 macOS가 실행을 막아요](#설치했는데-macos가-실행을-막아요)를 보세요.

### 소스에서 빌드하기

저장소 접근 권한이 있다면 Xcode Command Line Tools(`xcode-select --install`)로 직접 빌드해서 실행할 수 있습니다.

```bash
git clone https://github.com/inhobaek/abcz.git
cd abcz
make run
```

**처음 실행할 때 한 번만 하면 됩니다.** **시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용**에서 abcz를 허용하세요. 또 시스템 입력 소스에 **ABC**가 추가되어 있어야 합니다. 권한을 허용하면 앱이 이를 주기적으로 확인하기 때문에 보통은 다시 실행하지 않아도 동작을 시작합니다.

메뉴 막대 키캡을 누르고 **전환 조건 설정…**을 열면 쓸 특수키, 누르고 있는 시간, 전환 방식을 한 화면에서 바꿀 수 있습니다.

## 자주 묻는 질문

### 원래 쓰던 단축키(⌘C, ⌥ 조합 등)가 망가지지 않나요?

아니요. abcz는 원래 단축키 입력을 바꾸지 않습니다. 길게 누르기 전환은 특수키를 정해 둔 시간 동안 계속 누르고 있을 때만 일어나고, 그 전에 떼면 전환되지 않습니다.

### 실수로 전환될까 봐 걱정돼요.

누르고 있는 시간을 0.5초에서 5.0초까지 늘리거나 줄일 수 있습니다. 자주 쓰는 키는 대상에서 빼도 되고, 길게 누르기나 함께 누르기 가운데 하나만 켜 둘 수도 있습니다.

### 왜 손쉬운 사용 권한이 필요한가요?

특수키를 누르는 것을 알아채려면 macOS의 손쉬운 사용 권한이 있어야 합니다. **시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용**에서 abcz를 허용하세요.

### 메뉴 막대 키캡에 `!`가 보여요.

권한이나 입력 소스에 문제가 있다는 뜻입니다. 손쉬운 사용 권한이 허용되었는지, 시스템 입력 소스에 ABC가 추가되어 있는지 확인하세요. 키캡 메뉴에서 지금 상태를 볼 수 있습니다.

### ABC 말고 다른 영문 입력 소스(U.S. 등)로 바꿀 수 있나요?

지금은 macOS 입력 소스 ABC로 바꿉니다. 그래서 시스템 입력 소스에 ABC가 추가되어 있어야 합니다.

### 어떤 macOS에서 쓸 수 있나요?

macOS 13 Ventura 이상이 필요합니다.

### Fn 키도 쓸 수 있나요?

네. 대상 키로 고를 수 있습니다. 다만 처음 실행할 때는 Command, Option, Control, Shift만 선택되어 있고 Fn은 꺼져 있으니, **전환 조건 설정…**에서 켜 주세요.

### Homebrew로 지금 설치할 수 있나요?

네. 베타로 설치할 수 있습니다. `brew tap inhobaek/abcz https://github.com/inhobaek/abcz` 다음 `brew install --cask inhobaek/abcz/abcz`를 실행하세요. 서명되지 않은 베타라서 macOS가 첫 실행을 막을 수 있습니다.

### 설정은 저장되나요?

네. 바꾼 설정은 바로 적용되고 앱을 다시 실행해도 그대로입니다.

### 한글 입력 중에 백쿼트 대신 ₩가 입력돼요.

설정에서 백쿼트 옵션을 켜면 한글 입력 중에도 다른 키 없이 백쿼트 키만 누를 때 `₩` 대신 `` ` ``가 입력됩니다. 입력 소스는 바뀌지 않고, ⇧`(~)나 ⌘` 같은 조합은 원래대로 동작합니다. 옵션은 처음에 꺼져 있습니다. 현재 macOS 기본 한국어 두벌식 기준이며, 다른 자판은 지원 범위를 확인 중입니다.

### 한/영을 번갈아 바꾸는 토글인가요?

아니요. abcz는 현재 입력 소스가 무엇이든 항상 ABC만 선택합니다.

### 오픈 소스인가요?

네. abcz는 MIT 라이선스로 공개된 오픈 소스입니다. 소스 코드는 GitHub(https://github.com/inhobaek/abcz)에서 볼 수 있고, 버그나 제안은 이슈로 남겨 주세요.

### 설치했는데 macOS가 실행을 막아요

베타는 Apple 개발자 서명과 공증이 없어 처음 실행할 때 막힐 수 있습니다. Finder에서 `abcz.app`을 우클릭한 뒤 **열기**를 선택하거나, **시스템 설정 → 개인정보 보호 및 보안**에서 **그래도 열기**를 누르세요. 터미널에서는 `xattr -dr com.apple.quarantine /Applications/abcz.app`를 실행해도 됩니다. 업데이트 후에는 서명이 바뀌므로 **시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용**에서 abcz를 끄고 다시 켜거나, `-`로 지운 뒤 `+`로 다시 추가하세요.

## 프로젝트 구조

```
Assets/                      앱 아이콘과 메뉴 막대 SVG
Assets/menubar/04e3a3-brand.svg
                             이 README에 쓰는 브랜드 키캡
Sources/main.swift           메뉴 막대 앱
Info.plist                   번들 정보 (macOS 13 이상, 메뉴 막대 전용)
build.sh                     dist/abcz.app 빌드
Makefile                     build, run, clean
Tools/make_icns.c            AppIcon.icns 생성
site/                        정적 소개 페이지 소스 (아직 배포되지 않음)
Casks/abcz.rb                Homebrew cask
```

## 링크

- 앱 소스: [`Sources/main.swift`](Sources/main.swift)
- 소개 페이지 소스: [`site/`](site/)
- Homebrew cask: [`Casks/abcz.rb`](Casks/abcz.rb)
- [Issues](https://github.com/inhobaek/abcz/issues)
- 소개 페이지: 준비 중 (아직 배포된 URL 없음)

소개 페이지를 로컬에서 보려면:

```bash
python3 -m http.server 8000 --directory site
```

그다음 `http://localhost:8000`을 엽니다.

## 라이선스

MIT 라이선스입니다. 자세한 내용은 [LICENSE](LICENSE)를 보세요.
