# maebsi-app

서울 날씨에 맞는 옷차림을 보여주는 iOS 앱. Swift 6, SwiftUI, iOS 26 이상.

메인(옷을 밀어 날짜 넘기기), 캘린더(옷, 해, 달), 아침 알림 시각 고르기까지 있다. 알림은 시각만 저장하고 실제로 보내지는 않는다. 위젯은 아직 없다.

## 실행

모두 Mac의 터미널에서, 이 폴더 안에서 친다. Xcode 26 이상이 필요하고 `maebsi-server`가 먼저 켜져 있어야 한다.

처음 한 번:

```sh
brew install swiftlint swiftformat
git config core.hooksPath .githooks
open Maebsi.xcodeproj
```

Xcode에서 iPhone 시뮬레이터를 고르고 ⌘R을 누른다. 테스트는 ⌘U.

서버 없이 화면만 볼 때와 화면 테스트(⌘U)를 돌릴 때는 `python3 scripts/fake-server.py`를 켜 둔다.

실제 아이폰에 설치할 때는 `Config/Local.xcconfig.example`을 `Config/Local.xcconfig`로 복사하고 팀 ID와 Mac의 IP를 적는다. 사진까지 보려면 `maebsi-server`의 `.env`에서 `PUBLIC_BASE_URL`도 같은 IP로 바꾼다.

| 명령               | 하는 일        |
| ------------------ | -------------- |
| `swiftformat .`    | 모양 맞추기    |
| `swiftlint`        | 린트           |

### Mac이 없을 때

GitHub에 브랜치를 올리고 PR을 열면 GitHub의 Mac에서 린트, 빌드, 테스트를 한다. PR의 Checks → CI → Summary 맨 아래 `screenshots-regular`(iPhone 17)와 `screenshots-small`(iPhone SE)에서 시뮬레이터 화면을 받아 볼 수 있다. 20~30분 걸린다.

## 구조

```
Maebsi/
├── App/          앱 시작, 화면 오가기, 빌드 설정
├── Features/     화면 (Day = 메인, Calendar = 캘린더, Alarm = 아침 알림)
├── Components/   여러 화면이 쓰는 버튼과 안내
├── Design/       색, 글자, 간격, 움직임
├── Models/       서버 응답 타입, 날짜와 달 계산
├── Networking/   서버 호출
├── Storage/      폰에 저장하는 설정
├── Extensions/   기온 글자
└── Resources/    아이콘, 글꼴
MaebsiTests/      단위 테스트
MaebsiUITests/    앱을 직접 눌러 보는 테스트
Config/           서버 주소, Info.plist
scripts/          가짜 서버, 화면 사진 꺼내기
```

| 바꿀 것                         | 볼 곳                                             |
| ------------------------------- | ------------------------------------------------- |
| 색, 글자 크기, 움직이는 빠르기  | `Design/Theme.swift`                              |
| 메인 화면의 배치                | `Features/Day/DayView.swift`                      |
| 옷 넘기기                       | `Features/Day/OutfitStage.swift`                  |
| 불러오기, 오류 처리             | `Features/Day/DayViewModel.swift`                 |
| 캘린더 칸                       | `Features/Calendar/DayCell.swift`                 |
| 알림 창                         | `Features/Alarm/AlarmSheet.swift`                 |
| 서버 응답이 바뀌었을 때         | `Models/Recommendation.swift`, `DayRecord.swift`  |
| 서버 주소                       | `Config/Debug.xcconfig`, `Release.xcconfig`       |

글꼴은 [Pretendard](https://github.com/orioncactus/pretendard)(SIL Open Font License 1.1)이다.

규칙은 [docs/conventions.md](docs/conventions.md)에 있다.

## Spring과 비교하면

| Spring               | 여기                                 |
| -------------------- | ------------------------------------ |
| `Controller`         | `View` (입력을 받고 결과를 보여줌)   |
| `Service`            | `ViewModel` (판단과 흐름)            |
| `FeignClient`        | `RecommendationService`, `APIClient` |
| `application.yml`    | `Config/*.xcconfig`                  |
| `@MockBean`          | 테스트의 `StubService`               |
