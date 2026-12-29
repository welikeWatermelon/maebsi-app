# 앱 컨벤션

직접 만든 규칙이 아니라 Expo 공식 템플릿과 가이드, 널리 쓰이는 도구의 기본값을 따른다.
기본값과 다르게 정한 것은 이유를 함께 적는다.

## 1. 폴더

| 폴더              | 넣는 것                                                    |
| ----------------- | ---------------------------------------------------------- |
| `src/app/`        | 주소와 화면 연결만. 화면 내용은 `screens/`에 둔다          |
| `src/screens/`    | 화면 하나에 폴더 하나. 그 화면에서만 쓰는 조각도 같이 둔다 |
| `src/components/` | 두 화면 이상에서 쓰는 조각                                 |
| `src/hooks/`      | 여러 곳에서 쓰는 hook                                      |
| `src/constants/`  | 색, 카테고리처럼 바뀌지 않는 값                            |
| `src/api/`        | 서버 호출과 응답 타입                                      |
| `src/utils/`      | React를 모르는 순수 함수                                   |

- 가져다 쓰는 방향은 한쪽이다: `app → screens → components, hooks → constants → api, utils`
- 화면끼리 서로 가져다 쓰지 않는다. 같이 쓸 것은 `components/`로 옮긴다.
- 다른 폴더는 `@/`로, 같은 폴더는 `./`로 가져온다.

## 2. 이름

- 파일과 폴더는 kebab-case: `category-picker.tsx`
- 컴포넌트는 PascalCase, 함수와 변수는 camelCase, 고정 값은 UPPER_SNAKE_CASE
- hook은 `use`로 시작한다. 이벤트를 받는 prop은 `on`, 불리언은 `is`나 `has`로 시작한다.
- 이름 있는 export를 쓴다. `src/app/`만 expo-router 규칙 때문에 default export다.

## 3. 컴포넌트

- 한 컴포넌트는 한 가지를 보여준다. 길어지면 같은 폴더에 새 파일로 나눈다.
- 서버 데이터는 TanStack Query로만 가져온다. `useEffect`와 `useState`로 직접 부르지 않는다.
- 불러오는 중, 아직 준비 중, 오류, 사진 없음을 모두 처리한다.
- 스타일은 파일 맨 아래 `StyleSheet.create`에 둔다.
- 누르는 것에는 `accessibilityRole`을, 사진에는 `accessibilityLabel`을 넣는다.

## 4. 테스트

- 대상 파일 옆에 `*.test.ts(x)`로 둔다.
- 사용자가 보는 글자와 버튼으로 찾는다. 내부 상태를 직접 확인하지 않는다.
- 이름은 결과를 문장으로 쓴다. 예: `사진이 없는 날은 글로만 보여준다`

## 5. Git

- `main`은 항상 동작한다. `feat/...`, `fix/...` 브랜치에서 작업하고 PR로 합친다.
- 커밋은 [Conventional Commits](https://www.conventionalcommits.org/ko/v1.0.0/) 형식이다. 설명은 한국어로 쓴다. 예: `feat(today): 사진을 밀어 날짜를 바꾼다`

## 6. 자동으로 검사하는 것

커밋할 때와 GitHub에서 검사한다.

| 규칙                                  | 도구                                                   |
| ------------------------------------- | ------------------------------------------------------ |
| 모양 (따옴표, 줄 길이 80)             | Prettier 기본값, 작은따옴표                            |
| React와 Expo의 흔한 실수              | `eslint-config-expo` (공식 설정)                       |
| 폴더 방향, 순환 import                | `import/no-restricted-paths`, `import/no-cycle`        |
| 함수 50줄, 파일 300줄, 중첩 4단계     | ESLint 기본값                                          |
| 갈림길(복잡도) 10개                   | ESLint 기본값 20보다 엄격하게                          |
| 파일과 폴더 이름, default export 금지 | `eslint-plugin-check-file`, `import/no-default-export` |
| 커밋 메시지                           | commitlint                                             |

문서로만 지키는 것: 화면끼리 가져다 쓰지 않기, 이름 짓기, 접근성, 상태를 모두 처리했는지.

## 7. 참고한 자료

- [Expo 공식 템플릿](https://github.com/expo/expo/tree/main/templates/expo-template-default) (폴더, 파일 이름)
- [Expo 폴더 구조 가이드](https://expo.dev/blog/expo-app-folder-structure-best-practices) (`screens/`, 테스트와 스타일 위치)
- [bulletproof-react](https://github.com/alan2207/bulletproof-react) (한 방향으로만 가져다 쓰기)
- [토스 Frontend Fundamentals](https://github.com/toss/frontend-fundamentals) (같이 바뀌는 코드는 가까이)
- [clean-code-typescript](https://github.com/labs42io/clean-code-typescript) (함수와 이름)
