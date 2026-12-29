#!/bin/sh
# 화면 테스트가 찍은 사진을 결과 파일에서 꺼내 읽기 쉬운 이름으로 저장한다.
# 사용법: scripts/export-screenshots.sh <결과.xcresult> <저장할 폴더>
set -eu
result=$1 output=$2
mkdir -p "$output"
xcrun xcresulttool export attachments --path "$result" --output-path "$output"
python3 - "$output" <<'PYTHON'
import json, pathlib, sys

folder = pathlib.Path(sys.argv[1])
for test in json.loads((folder / "manifest.json").read_text()):
    for attachment in test["attachments"]:
        name = attachment["suggestedHumanReadableName"].rsplit("_", 2)[0].replace('"', "").replace(":", "")
        source = folder / attachment["exportedFileName"]
        # 테스트가 실패하면 화면 설명 글도 함께 나온다. 사진만 남긴다.
        if source.suffix == ".png":
            source.rename(folder / f"{name}.png")
        else:
            source.unlink()
PYTHON
