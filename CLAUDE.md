# maebsi-app

- 코드를 쓰기 전에 `docs/conventions.md`를 읽고 따른다.
- 끝내기 전에 `swiftformat --lint .`, `swiftlint`, `xcodebuild test`를 통과시킨다. Mac이 없으면 PR의 CI로 확인한다.
- 린트 규칙을 끄거나 `swiftlint:disable`을 쓰지 않는다. 규칙이 맞지 않으면 먼저 물어본다.
- 비밀 값, 인증서, 팀 ID는 커밋하지 않는다. 앱 안에 넣은 값은 누구나 꺼내 볼 수 있다.
- `main`에 바로 커밋하지 않는다. 브랜치를 만들고 PR로 합친다.
