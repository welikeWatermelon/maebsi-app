"""화면을 볼 때 쓰는 가짜 서버. 오늘부터 40일 전까지의 예시 추천을 준다.

주소 앞에 상황을 붙이면 그 상황으로 답한다. 예: http://localhost:3000/preparing
  (없음)      옷 사진이 있는 날
  no-photo    사진을 준비하지 못한 날
  preparing   오늘 추천이 아직 없는 새벽
  broken      서버 오류
"""

import json
import re
from datetime import date, datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

PORT = 3000
FIXTURES = Path(__file__).parent / "fixtures"
SCENARIOS = ("no-photo", "preparing", "broken")
RECORDED_DAYS = 40
OUTFITS = [
    [("네이비 울 코트", "#28324A"), ("아이보리 터틀넥 니트", "#EDE6D6"), ("블랙 울 슬랙스", "#1E1F22"), ("블랙 방수 부츠", "#17181A")],
    [("브라운 더플 코트", "#8A7A66"), ("인디고 데님 팬츠", "#33425C"), ("브라운 워커", "#4A3527")],
    [("카키 숏 패딩", "#5C6157"), ("베이지 코튼 팬츠", "#C9C2B4"), ("블랙 스니커즈", "#24262A")],
    [("크림 무스탕", "#D9D2C4"), ("그레이 울 슬랙스", "#4B4F57"), ("블랙 첼시 부츠", "#17181A")],
]
SKIES = [("CLEAR", "NONE"), ("OVERCAST", "SNOW"), ("CLOUDY", "NONE"), ("CLEAR", "NONE"), ("OVERCAST", "RAIN")]


def today() -> date:
    return datetime.now(timezone(timedelta(hours=9))).date()


def is_recorded(day: date, scenario: str) -> bool:
    age = (today() - day).days
    return (1 if scenario == "preparing" else 0) <= age <= RECORDED_DAYS


def look_at(day: date, category: str) -> int:
    return (day.toordinal() + (category == "CASUAL")) % len(OUTFITS)


def photo_url(look: int, scenario: str) -> str | None:
    return None if scenario == "no-photo" else f"http://localhost:{PORT}/outfit-{look}.webp"


def recommendation(day: date, category: str, scenario: str) -> dict:
    look = look_at(day, category)
    sky, precipitation = SKIES[day.toordinal() % len(SKIES)]
    url = photo_url(look, scenario)
    return {
        "date": day.isoformat(),
        "weather": {
            "source": "기상청",
            "periods": [
                {"period": "MORNING", "temperature": -6, "sky": "CLEAR", "precipitation": "NONE"},
                {"period": "DAY", "temperature": 2, "sky": sky, "precipitation": "NONE"},
                {"period": "EVENING", "temperature": -2, "sky": sky, "precipitation": precipitation},
            ],
        },
        "outfit": {"items": [{"name": name, "color": color} for name, color in OUTFITS[look]]},
        "image": url and {"url": url},
    }


def month_records(month: str, category: str, scenario: str) -> dict:
    days = [today() - timedelta(days=age) for age in range(RECORDED_DAYS, -1, -1)]
    records = []
    for day in days:
        if not day.isoformat().startswith(month) or not is_recorded(day, scenario):
            continue
        look = look_at(day, category)
        sky, precipitation = SKIES[day.toordinal() % len(SKIES)]
        records.append({
            "date": day.isoformat(),
            "temperature": day.toordinal() % 9 - 4,
            "sky": sky,
            "precipitation": precipitation,
            # 옷 사진이 없는 날도 섞어서 색 동그라미가 보이게 한다.
            "thumbnailUrl": None if day.day % 11 == 0 else photo_url(look, scenario),
            "colors": [color for _, color in OUTFITS[look]],
        })
    return {"month": month, "days": records}


class Handler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        photo = re.fullmatch(r"/(outfit-\d\.webp)", self.path)
        if photo:
            return self.reply(200, (FIXTURES / photo[1]).read_bytes(), "image/webp")
        scenario = next((name for name in SCENARIOS if self.path.startswith(f"/{name}/")), "")
        category = "CASUAL" if "category=CASUAL" in self.path else "MINIMAL"
        if scenario == "broken":
            return self.reply_json(500, {"code": "INTERNAL_ERROR"})
        month = re.search(r"month=(\d{4}-\d{2})", self.path)
        if month:
            return self.reply_json(200, month_records(month[1], category, scenario))
        day = date.fromisoformat(re.search(r"\d{4}-\d{2}-\d{2}", self.path)[0])
        if not is_recorded(day, scenario):
            return self.reply_json(404, {"code": "RECOMMENDATION_NOT_READY"})
        return self.reply_json(200, recommendation(day, category, scenario))

    def reply_json(self, status: int, body: dict) -> None:
        self.reply(status, json.dumps(body).encode(), "application/json")

    def reply(self, status: int, body: bytes, content_type: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
