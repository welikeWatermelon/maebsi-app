# 앱 컨벤션

직접 만든 규칙이 아니라 Apple의 지침과 널리 쓰이는 도구의 기본값을 따른다.
기본값과 다르게 정한 것은 이유를 함께 적는다.

## 1. 폴더

| 폴더          | 넣는 것                                                              |
| ------------- | -------------------------------------------------------------------- |
| `App/`        | 앱 시작, 빌드 설정 읽기, 서비스 연결                                 |
| `Features/`   | 화면마다 폴더 하나. View, ViewModel, 그 화면에서만 쓰는 조각         |
| `Components/` | 두 화면 이상에서 쓰는 조각. 버튼, 안내 문구                          |
| `Design/`     | 색, 글자, 간격, 움직임. 화면 모양을 바꿀 때 여기부터 본다            |
| `Models/`     | 서버 응답과 같은 모양의 타입, 날짜와 달 계산                         |
| `Networking/` | 서버 호출. 다른 곳에서는 서비스만 부른다                             |
| `Storage/`    | 폰에 저장하는 설정                                                   |
| `Extensions/` | `타입+기능.swift`. 두 곳 이상에서 쓰는 것만                          |
| `Resources/`  | 아이콘, 글꼴                                                         |

- 가져다 쓰는 방향은 한쪽이다: `App → Features → Components·Networking·Storage → Design·Models`
- 화면끼리 서로 가져다 쓰지 않는다. 같이 쓸 조각은 `Components/`로 옮긴다. 화면을 오가는 일은 `App/RootView`가 한다.
- 폴더에 파일을 넣으면 Xcode가 알아서 찾는다. `project.pbxproj`를 손으로 고칠 일이 없다.

## 2. 이름

[Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/)를 따른다.

- 타입은 `UpperCamelCase`, 나머지는 `lowerCamelCase`. 파일 이름은 안에 든 타입 이름과 같다. 디자인 값을 모은 `Theme.swift`만 예외다.
- 화면은 `DayView`, 상태는 `DayViewModel`, 서버 호출은 `RecommendationService`처럼 역할을 붙인다.
- 쓰는 자리에서 문장처럼 읽히게 짓는다. 줄임말을 쓰지 않는다.
- 불리언은 `is`, `has`로 시작한다.

## 3. 화면

- **View는 보여주기만 한다.** 서버 호출과 판단은 ViewModel이 한다.
- **ViewModel은 SwiftUI를 모른다.** `@Observable` 클래스이고 화면 상태를 `enum State` 하나로 나타낸다. 불러오는 중이면서 오류인 상태가 생길 수 없다.
- 불러오는 중, 준비 중, 오류, 사진 없음을 모두 처리한다.
- `body`가 길어지면 작은 View로 나눈다.
- 색, 글자, 간격, 움직임 시간을 화면 파일에 숫자로 적지 않는다. `Theme.swift`의 이름을 쓴다. 그 자리에서만 쓰는 여백은 예외다.
- 사진과 아이콘 버튼에는 `accessibilityLabel`을 넣는다. 움직임은 "동작 줄이기"를 켠 폰에서 멈춘다.

## 4. 코드

- `struct`와 `let`을 먼저 쓴다. `class`는 ViewModel처럼 상태를 나눠 가질 때만 쓴다.
- `!`로 강제로 풀지 않는다. `guard`로 먼저 걸러낸다.
- 비동기는 `async/await`만 쓴다.
- 프로토콜은 테스트에서 바꿔 끼울 때처럼 구현이 둘 이상일 때만 만든다.
- 바깥 라이브러리를 쓰지 않는다. 필요해지면 이유를 이 문서에 적고 넣는다.
- 주석은 **왜** 그렇게 했는지만 적는다.

## 5. 테스트

- Swift Testing(`@Test`, `#expect`)을 쓴다. 함수 이름에 결과를 문장으로 쓴다. 예: ``func `취소된 요청의 결과는 버린다`()``
- ViewModel과 서버 응답 읽기를 테스트한다. 화면은 `MaebsiUITests`가 가짜 서버로 앱을 직접 눌러 보고 사진을 남긴다. 화면 테스트는 느려서 큰 흐름만 둔다.
- 화면 테스트만 XCTest를 쓴다. Swift Testing은 화면 누르기를 지원하지 않는다.

## 6. Git

- `main`은 항상 동작한다. `feat/...`, `fix/...` 브랜치에서 작업하고 PR로 합친다.
- 커밋은 [Conventional Commits](https://www.conventionalcommits.org/ko/v1.0.0/) 형식이다. 설명은 한국어로 쓴다. 예: `feat(day): 사진을 밀어 날짜를 바꾼다`

## 7. 자동으로 검사하는 것

| 규칙                                                | 도구                                  | 언제      |
| --------------------------------------------------- | ------------------------------------- | --------- |
| 띄어쓰기, 줄바꿈                                    | SwiftFormat 기본값                    | GitHub CI |
| 함수 50줄, 갈림길(복잡도) 10개, 파일 400줄          | SwiftLint 기본값                      | GitHub CI |
| `!`로 강제로 풀기 금지                              | SwiftLint 선택 규칙                   | GitHub CI |
| 화면 코드와 서버 코드의 자리                        | SwiftLint 직접 만든 규칙 2개          | GitHub CI |
| 동시에 같은 값을 고치는 실수, 모든 경고             | Swift 6, 경고를 오류로                | 빌드      |
| 커밋 메시지                                         | `.githooks/commit-msg`                | 커밋      |

문서로만 지키는 것: 화면끼리 가져다 쓰지 않기, 이름 짓기, 접근성, 상태를 모두 처리했는지.

## 8. 기본값과 다르게 정한 것

- **ViewModel을 쓴다.** Apple 예제는 ViewModel 없이 만들기도 한다. 화면 상태를 서버 없이 테스트하려고 두었고, 세어 본 실제 앱들도 모두 쓴다.
- **iOS 26부터 지원한다.** 2026년 6월 Apple 집계로 아이폰의 79%가 iOS 26이었다. 새 앱이라 옛 버전에 맞출 이유가 적다.

## 9. 참고한 자료

- [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/) (이름)
- Apple 예제 [Food Truck](https://github.com/apple/sample-food-truck), [Backyard Birds](https://github.com/apple/sample-backyard-birds) (기능별 폴더)
- [SwiftLint](https://github.com/realm/SwiftLint), [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) (기본 규칙)

공개된 실제 iOS 앱 13개(Signal, Firefox, Wikipedia, WordPress, DuckDuckGo 등)를 2026-12-30에 세어 보고 정했다. SwiftLint 설정이 있는 곳은 11개, `ViewModel` 파일은 13개 모두에 있었고, SwiftFormat 설정이 있는 곳은 6개였다.
