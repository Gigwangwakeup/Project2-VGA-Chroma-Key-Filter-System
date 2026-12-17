# FPGA 4컷 포토부스 (MVP)

Basys3(OV7670, QQVGA 160x120 → VGA 4배 확대 출력) → VGA→HDMI → 캡처보드 → PC

## 설치
    python -m pip install -r requirements.txt

## 테스트 순서
1. `python main.py --fake` — 하드웨어 없이 전체 흐름 확인
2. `python calibrate.py --list` — 캡처보드 장치 번호 확인 → `config.yaml` 의 `capture.device` 수정
3. `python calibrate.py` — `A`(자동) 또는 `D`(드래그)로 영상 영역 지정 → `S` 저장
   - "result 160x120 (x4)" 창이 FPGA 화면과 똑같이 보이면 OK
4. `python main.py` — 실제 촬영

## 조작
| 키 | 동작 |
|---|---|
| SPACE | 촬영 시작 / 결과 화면 넘기기 |
| ← → | 프레임 색 선택 (프레임 선택 화면) |
| ENTER | 저장 (프레임 선택 화면) |
| R | 다시 찍기 (프레임 선택 화면) |
| ESC | 취소 / 대기화면에서 종료 |
| F11 | 전체화면 |

결과: `output/YYYYMMDD_HHMMSS/` 에 `shot1~4.png`(160x120 원본) + `strip.png`(704x2182)

## 튜닝 포인트 (config.yaml)
- 캡처가 카운트다운보다 늦게/빠르게 찍히면 `booth.shot_delay_ms`
- 캡처보드가 1080p 미지원이면 `capture.width/height` 를 1280x720 등으로
- 스트립 문구/기본 프레임: `strip` 항목, 프레임 색 추가는 `booth/compose.py` 의 `FRAME_THEMES`

## 폰트 (assets/fonts, SIL OFL)
- Galmuri (픽셀 폰트, quiple) — 제목/숫자
- Pretendard (orioncactus) — 본문
