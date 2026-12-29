#!/bin/sh
# 시뮬레이터에서 앱을 켜고 밝은 화면과 어두운 화면을 찍는다.
# 사용법: scripts/take-screenshots.sh <Maebsi.app 경로> <시뮬레이터 이름> <저장할 폴더>
set -eu
app=$1 device=$2 output=$3
bundle_id=com.welikewatermelon.maebsi

python3 "$(dirname "$0")/fake-server.py" &
server=$!
trap 'kill $server' EXIT

xcrun simctl boot "$device" 2>/dev/null || true
xcrun simctl bootstatus "$device" -b
xcrun simctl install "$device" "$app"
mkdir -p "$output"
for appearance in light dark; do
    xcrun simctl ui "$device" appearance "$appearance"
    xcrun simctl launch --terminate-running-process "$device" "$bundle_id"
    sleep 8
    xcrun simctl io "$device" screenshot "$output/today-$appearance.png"
done
