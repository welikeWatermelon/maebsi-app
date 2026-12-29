#!/bin/sh
# 화면 테스트가 찍은 사진을 결과 파일에서 꺼내 읽기 쉬운 이름으로 저장한다.
# 사용법: scripts/export-screenshots.sh <결과.xcresult> <저장할 폴더>
set -eu
result=$1 output=$2
mkdir -p "$output"
xcrun xcresulttool export attachments --path "$result" --output-path "$output"
python3 - "$output" <<'PYTHON'
import json, pathlib, re, sys

folder = pathlib.Path(sys.argv[1])
for test in json.loads((folder / "manifest.json").read_text()):
    for attachment in test["attachments"]:
        source = folder / attachment["exportedFileName"]
        name = pathlib.Path(attachment["suggestedHumanReadableName"]).stem
        # 테스트가 붙인 번호와 GitHub이 받지 않는 글자를 뺀다. 실패하면 그때의 화면과 녹화도 함께 나온다.
        name = re.sub(r"_\d+_[0-9A-F-]{36}$", "", name)
        name = re.sub(r"[^\w .-]", "", name)
        source.rename(folder / f"{name}{source.suffix}")
PYTHON
