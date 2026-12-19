# Whisper로 만드는 AI 자막 자동 생성

발표자료(FOSS_기말과제_PPT.pptx)의 텍스트 버전입니다.

---

## 1~2. 인트로

Software Tool Time

---

## 3. Whisper로 만드는 AI 자막 자동 생성

- 강사
  - 아주대학교 디지털미디어학과 길혜리
- 목표
  - 오픈소스 음성 인식 AI Whisper로 영상 자막(SRT) 자동 생성
  - Subtitle Edit으로 인식 오류와 싱크 보정
  - Bash 스크립트로 여러 파일을 한 번에 처리
- 사전 준비
  - macOS (Apple Silicon 권장), Homebrew, Python 3.9 이상
  - 터미널 기초 명령어에 대한 지식 (cd, ls 등)

---

## 4. 목차

1. Whisper 소개
2. 설치 (macOS)
3. 첫 자막 만들기
4. Subtitle Edit으로 보정하기
5. AI와 함께 만드는 Bash 일괄 처리
6. 한계와 팁

---

## 5. 왜 자동 자막인가?

- 자막은 접근성(청각장애인, 소리 없이 보는 시청자)과 검색에 중요
- 직접 타이핑하면 영상 길이의 몇 배 시간이 걸림
- 유료 서비스는 비용, 업로드에 따른 개인정보 문제
- → 무료 + 내 컴퓨터에서 실행되는 AI로 해결

---

## 6. Whisper란?

- OpenAI가 2022년 공개한 오픈소스 음성 인식(ASR) 모델
- 라이선스: MIT (코드 + 모델 가중치 모두 공개)
- 한국어 포함 다국어 인식, 번역 기능
- 로컬 실행 → 인터넷 업로드 없이, 무료로 사용
- 결과를 SRT / VTT / TXT / JSON 등으로 저장

---

## 7. 모델 크기 비교

| 모델 | 파라미터 | 특징 |
|---|---|---|
| tiny | 39M | 가장 빠름, 정확도 낮음 |
| base | 74M | 빠름 |
| small | 244M | 속도·정확도 균형 (이번 실습) |
| medium | 769M | 느리지만 정확 |
| large | 1550M | 가장 정확, 가장 무거움 |
| turbo | 809M | large를 빠르게 개선한 버전 |

---

## 8. 작업 흐름

- 음성/영상 파일 → Whisper (AI 인식) → SRT 자막 → Subtitle Edit (보정) → 완성 자막
- 여러 파일이라면? → Bash 스크립트로 한 번에 처리

---

## 9. 설치 (macOS)

```bash
# 1. ffmpeg (음성/영상 읽기용)
brew install ffmpeg

# 2. 프로젝트 폴더 + 파이썬 가상환경
python3 -m venv .venv
source .venv/bin/activate

# 3. Whisper 설치
pip install -U openai-whisper
```

---

## 10. [실습] 첫 자막 만들기

```bash
whisper test.m4a --model small --language ko --output_format srt
```

| 옵션 | 의미 |
|---|---|
| `--model` | 모델 크기 (tiny ~ large, turbo) |
| `--language ko` | 한국어로 지정 (자동 감지 생략 → 더 정확) |
| `--output_format srt` | 자막 파일 형식 |
| `--output_dir` | 결과 저장 폴더 |

- 처음 실행 시 모델 다운로드 (small 약 460MB)
- `FP16 is not supported on CPU` 경고 → Mac에서는 정상

---

## 11. SRT 파일 구조

- 번호 / 시작 --> 끝 시간 / 자막 내용 / 빈 줄
- 텍스트 파일이라 메모장으로도 수정 가능

```
1
00:00:00,000 --> 00:00:10,000
안녕하세요 이번 영상에서는 오픈소스 음성 인식 AI인 위스퍼를...

2
00:00:10,000 --> 00:00:16,000
설치부터 자막 보정 그리고 여러 파일을...
```

---

## 12. 인식 결과 분석

- 잘하는 것
  - 일반 문장은 거의 정확
  - "사백육십 메가바이트" → 460MB, "1920 곱하기 1080" → 1920x1080 자동 변환
- 자주 틀리는 것
  - 외래어, 또는 고유 명사

| 인식 결과 | 실제 |
|---|---|
| 홍보 / FFMPG | 홈브루 / ffmpeg |
| 파이성 가성환경 | 파이썬 가상환경 |
| 기토브 | 깃허브 |
| 스마움 | 스몰 |

- → 사람의 보정이 필요 → Subtitle Edit

---

## 13. Mac 사용자 팁: whisper.cpp

- 원본 Whisper(Python)는 Mac GPU(Metal)를 쓰지 못하고 CPU로 실행
- whisper.cpp: C/C++로 다시 구현한 오픈소스 (MIT)
  - Apple Silicon의 Metal / Core ML 가속 사용
  - 같은 모델로 만들어졌기 때문에 정확도는 같고 속도는 빠르다.
- 긴 영상을 자주 처리한다면 고려

---

## 14. Subtitle Edit 소개

- 무료 오픈소스 자막 편집기 (MIT)
- Subtitle Edit 5 (2026): Windows / macOS / Linux 네이티브 지원
- 파형(waveform) 보며 싱크 조정, 300개 이상 자막 형식 지원

```bash
brew install --cask subtitle-edit
```

---

## 15. [실습] Subtitle Edit으로 보정하기

1. 영상 열기 + SRT 열기
2. 오타 수정: 찾아 바꾸기로 반복되는 오류 한 번에 수정
3. 싱크 조정: 파형을 보며 자막 시작/끝 시간 맞추기
4. 긴 자막 나누기
5. 저장 → `terms_edited.srt`

---

## 16. AI와 함께 만드는 Bash 일괄 처리

- AI에게 요청한 내용
  - "폴더 안의 영상/음성 파일을 whisper로 한 번에 srt로 바꾸는 bash 스크립트. 이미 자막이 있으면 건너뛰고, 파일별 처리 시간을 출력해줘. macOS 기본 bash에서 동작하게."
- AI 코드를 그대로 쓰지 않고 확인할 것
  - 파일 이름에 띄어쓰기가 있어도 동작하는가? (따옴표)
  - 파일이 없을 때 오류가 나지 않는가? (nullglob)
  - macOS 기본 bash(3.2)에서도 되는 문법인가?

---

## 17. 스크립트 핵심

```bash
for f in "$INPUT_DIR"/*.{mp4,mov,m4a,mp3,wav}; do
  name=$(basename "${f%.*}")
  if [ -f "$OUTPUT_DIR/$name.srt" ]; then
    echo "건너뜀: $name (이미 자막 있음)"
    continue
  fi
  whisper "$f" --model "$MODEL" --language ko \
    --output_format srt --output_dir "$OUTPUT_DIR"
done
```

- `${f%.*}`: 확장자 제거
- `[ -f ... ]`: 이미 처리한 파일 건너뛰기
- 사용법: `./scripts/batch_transcribe.sh input [모델] [출력폴더]`

---

## 18. [실습] 일괄 처리 실행

```bash
./scripts/batch_transcribe.sh input
```

- 4개 파일 → `output/`에 SRT 4개 생성
- 다시 실행하면 → 전부 "건너뜀"

---

## 19. 한계와 팁

- 고유명사·외래어 오인식 → `--initial_prompt`로 힌트 제공
  - 예) `--initial_prompt "Homebrew, ffmpeg, GitHub, Subtitle Edit"`
- 무음 구간에서 없는 말을 만들어내는 경우(환각) → 꼭 검토
- 모델이 클수록 정확하지만 느림 → 용도에 맞게 선택
- AI 결과는 초안, 마무리는 사람이

---

## 20. 정리

- Whisper: 무료·오픈소스·로컬 AI 자막 생성
- Subtitle Edit: 오류와 싱크 보정
- Bash 스크립트: 여러 파일 자동 처리
- 코드와 자료: GitHub `foss-2026-2-final`

---

## 21~22. 아웃트로

Software Tool Time (소프트웨어 툴 타임)

Copyright 2026, Ajou University and Authors (CC-BY-NC 4.0) Ajou University

- Visit "Software Tool Time" channel in YouTube : https://www.youtube.com/c/SoftwareToolTime
- All product names, trademarks, and/or company names are used solely for identification and belong to their respective owners.
- "Software Tool Time" video is licensed to the public under a Creative Commons Attribution 4.0 License (https://creativecommons.org/license/by/4.0/)
- Twin Musicom's African Drums (Sting) is licensed to the public under a Creative Commons Attribution 4.0 License (Artist: http://www.twinmusicom.org/)
