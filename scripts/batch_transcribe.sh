#!/bin/bash
# 폴더 안의 영상/음성 파일을 Whisper로 한 번에 자막(.srt)으로 변환
# 사용법: ./scripts/batch_transcribe.sh <입력폴더> [모델=small] [출력폴더=output]
set -euo pipefail

INPUT_DIR="${1:?사용법: $0 <입력폴더> [모델] [출력폴더]}"
MODEL="${2:-small}"
OUTPUT_DIR="${3:-output}"
mkdir -p "$OUTPUT_DIR"

shopt -s nullglob nocaseglob
count=0
for f in "$INPUT_DIR"/*.{mp4,mov,m4a,mp3,wav}; do
  name=$(basename "${f%.*}")
  if [ -f "$OUTPUT_DIR/$name.srt" ]; then
    echo "건너뜀: $name (이미 자막 있음)"
    continue
  fi
  echo "처리 중: $f"
  start=$(date +%s)
  whisper "$f" --model "$MODEL" --language ko \
    --output_format srt --output_dir "$OUTPUT_DIR" --verbose False
  echo "완료: $name.srt ($(( $(date +%s) - start ))초)"
  count=$((count + 1))
done
echo "총 ${count}개 파일 처리 완료"
