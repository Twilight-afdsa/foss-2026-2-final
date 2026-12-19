# Whisper로 만드는 AI 자막 자동 생성

설치부터 Subtitle Edit 보정, Bash 일괄 처리까지

- 과목: 오픈소스SW입문 (2026-2) 기말 프로젝트 / Software Tool Time
- 작성: 디지털미디어학과 길혜리
- 실습 환경: macOS (Apple Silicon), Python 3.9, openai-whisper 20250625, Subtitle Edit 5

## 주제 선정 이유

영상 자막을 직접 타이핑하면 시간이 오래 걸리고, 유료 자동 자막 서비스는 영상을 외부 서버에 올려야 합니다.
Whisper는 무료 오픈소스이고 내 컴퓨터에서 실행되기 때문에 비용과 개인정보 문제 없이 AI를 통한 음성/영상 자막을 쉽게 만들 수 있습니다.
또 Subtitle Edit이 버전 5부터 macOS를 지원하게 되어, Mac에서도 Windows와 같은 방식으로 자막을 만들고 보정할 수 있게 되었습니다.
디지털미디어 전공인 만큼 영상을 다루는 일이 많고, 자막 같은 경우에는 대개 유료 서비스를 이용하기 때문에 쉽게 자막을 로컬에서도 생성, 수정할 수 있는 방법이 있는지를 고안해보고자 해당 주제를 선정하였습니다.

## 사용한 도구

| 도구 | 용도 | 라이선스 |
|---|---|---|
| Whisper (openai-whisper) | 음성 인식, SRT 자막 생성 | MIT |
| ffmpeg | 음성/영상 파일 읽기 | LGPL/GPL |
| Subtitle Edit 5 | 자막 오타, 싱크 보정 | MIT |
| Bash | 여러 파일 일괄 처리 | GPL |

## 사용법

```bash
brew install ffmpeg
python3 -m venv .venv
source .venv/bin/activate
pip install -U openai-whisper

# 파일 하나
whisper test.m4a --model small --language ko --output_format srt

# 폴더 전체 (이미 자막이 있는 파일은 건너뜀)
./scripts/batch_transcribe.sh input
```

## 파일 구성

- `scripts/batch_transcribe.sh` : 폴더 안의 영상/음성 파일을 한 번에 SRT로 변환
- `samples/terms.srt` : Whisper가 만든 원본 자막 + Subtitle edit으로 직접 수정한 버전.
- `slides/slides.md` : 발표자료 텍스트

## 실습 결과

small 모델로 30초 내외 음성 4개를 처리했고, 파일당 몇 초 정도가 소요되었습니다. 
일반 문장은 거의 정확한 결과가 도출되었고, "사백육십 메가바이트"를 460MB로 바꿔 적는 등 숫자 표기도 잘 처리했습니다.
반면 외래어와 고유명사는 자주 틀리는 문제가 있었습니다. 

| 인식 결과 | 실제 |
|---|---|
| 홍보 / FFMPG | 홈브루 / ffmpeg |
| 파이성 가성환경 | 파이썬 가상환경 |
| 기토브 | 깃허브 |

그래서 Whisper 결과는 초안으로 쓰고, Subtitle Edit에서 직접 확인하고 고치는 과정이 필요했습니다.

## AI 활용

- 자막 생성: Whisper (음성 인식 AI) 
- 일괄 처리 스크립트: 채팅형 AI로 초안을 받은 뒤, 띄어쓰기가 있는 파일 이름, 파일이 없는 경우, macOS 기본 bash(3.2) 호환 여부를 확인하고 수정했습니다.

## 느낀 점

몇 년 전까지만 해도 자막을 자동으로 만들어주는 기능은 신기술에 속하는 축이었습니다. 말하는 내용을 그대로 자막으로 변환해주는 기능을 가장 대표로 내세운 영상 편집 툴 광고도 성행했던 기억이 납니다. 
그런데 이제는 그런 영상 편집 툴 없이, 터미널과 bash, 일부 스크립트만으로도 AI를 활용하여 직접 프로그램을 로컬에서 돌리고 실행할 수 있게 되었습니다. 
그 과정을 직접 진행해보고 다른 사람들에게 알리는 이 모든 과정 자체가 새롭고 즐겁게 느껴집니다.
