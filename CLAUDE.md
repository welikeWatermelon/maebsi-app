# maebsi-app

@AGENTS.md

- 코드를 쓰기 전에 `docs/conventions.md`를 읽고 따른다.
- 끝내기 전에 `npm run lint`, `npm run typecheck`, `npm test`를 모두 통과시킨다.
- 린트 규칙을 끄거나 `eslint-disable`을 쓰지 않는다. 규칙이 맞지 않으면 먼저 물어본다.
- `EXPO_PUBLIC_` 값은 앱 안에 그대로 들어간다. 비밀 값을 넣지 않는다.
- `main`에 바로 커밋하지 않는다. 브랜치를 만들고 PR로 합친다.
