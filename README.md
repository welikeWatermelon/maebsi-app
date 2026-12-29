# maebsi-app

서울 날씨에 맞는 옷차림을 보여주는 iOS 앱. Swift 6, SwiftUI, iOS 26 이상.

지금은 오늘 옷차림을 서버에서 받아 보여주는 것까지 된다. 화면 모양은 디자인 확정 전이라 최소한으로만 두었다. 알림과 위젯은 아직 없다.

## 실행

모두 Mac의 터미널에서, 이 폴더 안에서 친다. Xcode 26 이상이 필요하고 `maebsi-server`가 먼저 켜져 있어야 한다.

처음 한 번:

```sh
brew install swiftlint swiftformat
git config core.hooksPath .githooks
open Maebsi.xcodeproj
```

Xcode에서 iPhone 시뮬레이터를 고르고 ⌘R을 누른다. 테스트는 ⌘U.

서버 없이 화면만 볼 때는 `python3 scripts/fake-server.py`를 켜 두거나, 화면 파일을 열어 미리보기를 쓴다.

실제 아이폰에 설치할 때는 `Config/Local.xcconfig.example`을 `Config/Local.xcconfig`로 복사하고 팀 ID와 Mac의 IP를 적는다. 사진까지 보려면 `maebsi-server`의 `.env`에서 `PUBLIC_BASE_URL`도 같은 IP로 바꾼다.

| 명령               | 하는 일        |
| ------------------ | -------------- |
| `swiftformat .`    | 모양 맞추기    |
| `swiftlint`        | 린트           |

### Mac이 없을 때

GitHub에 브랜치를 올리고 PR을 열면 GitHub의 Mac에서 린트, 빌드, 테스트를 한다. PR의 Checks → CI → Summary 맨 아래 `screenshots`에서 시뮬레이터 화면을 받아 볼 수 있다. 10~20분 걸린다.

## 구조

```
Maebsi/
├── App/          앱 시작, 빌드 설정, 서비스 연결
├── Features/     화면 (Today = 오늘 옷차림)
├── Models/       서버 응답 타입
├── Networking/   서버 호출
├── Extensions/   기온 글자 등
└── Resources/    색, 아이콘
MaebsiTests/      테스트
Config/           서버 주소, Info.plist
scripts/          가짜 서버, 화면 찍기
```

| 바꿀 것                 | 볼 곳                                  |
| ----------------------- | -------------------------------------- |
| 오늘 화면 모양          | `Features/Today/TodayView.swift`, `OutfitView.swift` |
| 불러오기, 오류 처리     | `Features/Today/TodayViewModel.swift`  |
| 서버 응답이 바뀌었을 때 | `Models/Recommendation.swift`          |
| 서버 주소               | `Config/Debug.xcconfig`, `Release.xcconfig` |

규칙은 [docs/conventions.md](docs/conventions.md)에 있다.

## Spring과 비교하면

| Spring               | 여기                                 |
| -------------------- | ------------------------------------ |
| `Controller`         | `View` (입력을 받고 결과를 보여줌)   |
| `Service`            | `ViewModel` (판단과 흐름)            |
| `FeignClient`        | `RecommendationService`, `APIClient` |
| `application.yml`    | `Config/*.xcconfig`                  |
| `@MockBean`          | 테스트의 `StubService`               |
