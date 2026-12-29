# maebsi-app

서울 날씨에 맞는 옷차림을 보여주는 iOS 앱. Expo SDK 58, React Native, TypeScript.

지금은 오늘 옷차림을 서버에서 받아 보여주는 것까지 된다. 화면 모양은 디자인 확정 전이라 최소한으로만 두었다. 알림과 위젯은 아직 없다.

## 실행

모두 내 Windows 컴퓨터의 PowerShell에서, 이 폴더 안에서 친다. `maebsi-server`가 먼저 켜져 있어야 한다.

처음 한 번:

```powershell
npm ci
Copy-Item .env.example .env
ipconfig       # "IPv4 주소"를 확인한다. 예: 192.168.0.10
notepad .env   # EXPO_PUBLIC_API_URL=http://192.168.0.10:3000
```

아이폰에서 사진까지 보려면 `maebsi-server`의 `.env`에서 `PUBLIC_BASE_URL`도 같은 주소로 바꾼다.

매번:

```powershell
npm start
```

아이폰에 Expo Go를 깔고, 컴퓨터와 같은 와이파이에서 화면에 나온 QR 코드를 카메라로 찍는다.

| 명령                | 하는 일          |
| ------------------- | ---------------- |
| `npm run lint`      | 린트와 모양 검사 |
| `npm run typecheck` | 타입 검사        |
| `npm test`          | 테스트           |

## 구조

```
src/
├── app/          주소와 화면 연결
├── screens/      화면 (today/ = 오늘 옷차림)
├── components/   여러 화면이 쓰는 조각
├── hooks/        데이터 가져오기, 테마
├── constants/    색, 카테고리
├── api/          서버 호출과 응답 타입
└── utils/        순수 함수
```

| 바꿀 것                 | 볼 곳                               |
| ----------------------- | ----------------------------------- |
| 오늘 화면 모양          | `screens/today/`                    |
| 색                      | `constants/theme.ts`                |
| 서버 응답이 바뀌었을 때 | `api/recommendations.ts`            |
| 재시도 방식             | `hooks/use-today-recommendation.ts` |
| 앱 이름, 아이콘         | `app.json`, `assets/images/`        |

규칙은 [docs/conventions.md](docs/conventions.md)에 있다.
