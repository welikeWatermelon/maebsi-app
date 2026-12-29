"""앱 화면을 찍을 때 쓰는 가짜 서버. 예시 추천과 단색 사진을 준다."""

import json
import struct
import zlib
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = 3000
RECOMMENDATION = {
    "date": "2027-01-15",
    "category": "MINIMAL",
    "weather": {
        "source": "기상청",
        "periods": [
            {"period": "MORNING", "temperature": -6},
            {"period": "DAY", "temperature": 1},
            {"period": "EVENING", "temperature": -2},
        ],
    },
    "outfit": {
        "summary": "저녁에 눈 소식이 있어요. 차콜 울 코트에 블랙 방수 부츠를 추천해요.",
        "items": [{"name": name} for name in ("차콜 울 코트", "아이보리 터틀넥 니트", "블랙 울 슬랙스", "블랙 방수 부츠")],
    },
    "image": {"url": f"http://localhost:{PORT}/photo.png", "alt": "차콜 울 코트 차림"},
}


def make_png(width: int, height: int, color: bytes) -> bytes:
    def chunk(kind: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    pixels = zlib.compress((b"\0" + color * width) * height)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", pixels) + chunk(b"IEND", b"")


class Handler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        is_photo = self.path == "/photo.png"
        body = make_png(300, 400, b"\xc8\xcc\xd0") if is_photo else json.dumps(RECOMMENDATION).encode()
        self.send_response(200)
        self.send_header("Content-Type", "image/png" if is_photo else "application/json")
        self.end_headers()
        self.wfile.write(body)


HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
