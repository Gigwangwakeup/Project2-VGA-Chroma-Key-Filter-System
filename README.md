# VGA Chroma Key & Filter System

Basys3 FPGA에서 OV7670 카메라 영상을 실시간으로 처리해 VGA로 출력하는 팀 프로젝트입니다.

> 이 저장소는 [팀 원본 저장소](https://github.com/Park-Yul/Project2-VGA-Chroma-Key-Filter-System)의 Fork이며, 제가 담당한 부분을 정리했습니다.
> 실행 방법, 핀 배치, 전체 명령어는 원본 README에 있습니다.

- 데모 영상: (유튜브 링크)
- 홈페이지: https://gigwangwakeup.github.io/

## 담당 역할

| 구분 | 내용 |
| --- | --- |
| SCCB Master | OV7670 레지스터를 읽고 쓰는 통신 모듈 |
| IP 통합 | SCCB 모듈을 AXI4-Lite IP로 패키징하고 MicroBlaze 시스템에 연결 |
| 배경 저장 방식 제안 | 부족한 BRAM 대신 LUT 로직으로 크로마키 배경 2장 구현 |
| Frame Buffer / Reader 개선 | 디더링과 YUV422 입력으로 색 등고선 완화, 메모리 분할로 늘어난 BRAM 사용량 축소 |
| Chromakey 일부 수정 | 초록 판정을 절대 범위에서 다른 채널과의 차이로 변경, 배경 좌표와 지연 보정 |

- 다른 팀원 담당: 영상 필터, Chromakey 초기 구현, MicroBlaze 펌웨어(C)
- 교육 과정에서 만든 모듈 사용: VGA Decoder, OV7670 Controller, Pipeline

## 시스템 구조

```mermaid
flowchart LR
    BT[스마트폰 Bluetooth] -->|UART| MB[MicroBlaze]
    MB -->|AXI4-Lite| SCCB[SCCB IP]
    SCCB -->|SIOC / SIOD| CAM[OV7670]
    CAM --> FB[Frame Buffer]
    FB --> RGB[YUV422 to RGB444]
    RGB --> CK[Chroma Key]
    BG[배경 ROM - LUT] --> CK
    CK --> FT[Filter]
    FT --> VGA[VGA 640x480]
    MB -->|AXI4-Lite| CK
    MB -->|AXI4-Lite| FT
    style SCCB fill:#cce5ff,stroke:#0066cc
```

파란색이 직접 담당한 SCCB IP입니다. Frame Buffer, YUV 변환, Chroma Key는 일부를 수정했습니다.

## Key 설계: BRAM 없이 배경 이미지 2장 구현

- **배경:** 교육 실습에서 640x480 이미지가 LUT로 합성되어 279%로 초과했고, 320x240으로 줄여도 BRAM의 72%를 차지
- **상황:** 프레임 버퍼까지 들어가면 배경 이미지를 넣을 BRAM이 부족할 것으로 예상
- **아이디어:** 배경은 내용이 바뀌지 않으므로, 크기를 줄여 BRAM 대신 LUT 로직(Distributed ROM)으로 구현
- **구현:** 160x120으로 저장하고 화면에는 가로세로 4배로 확대해 출력

최종 BRAM 사용량은 다음과 같습니다.

| 사용처 | BRAM |
| --- | --- |
| Frame Buffer | 40 |
| MicroBlaze Local Memory | 4 |
| ILA (디버깅용) | 4 |
| 3x3 필터 라인 버퍼 | 0.5 |
| **크로마키 배경 2장** | **0** (LUT 약 31% 사용) |
| **합계** | **48.5 / 50 (97%)** |

배경 2장을 BRAM에 저장하려면 최소 12.5개가 필요해 남은 공간에 넣을 수 없었습니다.

## SCCB Master

- 소스: [ov7670_sccb.sv](ip_repo/sccbip_1.0/sccbip_1.0/src/ov7670_sccb.sv)
- 100 MHz 입력 클럭에서 SIOC 100 kHz 생성
- 쓰기: START, ID(0x42), 레지스터 주소, 데이터, STOP
- 읽기: 주소를 쓰고 STOP한 뒤, 다시 START하여 ID(0x43)로 데이터 수신
- SIOD는 Low 또는 Hi-Z로만 구동 (open-drain)
- 9번째 비트에서 응답이 없으면 `ack_err` 표시

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> START: start
    START --> ID_PHASE
    ID_PHASE --> REG_PHASE: 주소 전송
    ID_PHASE --> READ_PHASE: 읽기 두 번째 구간
    REG_PHASE --> WRITE_PHASE: 쓰기
    REG_PHASE --> STOP: 읽기
    WRITE_PHASE --> STOP
    READ_PHASE --> STOP
    STOP --> START: 읽기 두 번째 구간 시작
    STOP --> IDLE: 완료
```

### AXI4-Lite 레지스터 맵

| 주소 | 접근 | 비트 | 내용 |
| --- | --- | --- | --- |
| `0x00` | R/W | `[0]` | `start` (0에서 1로 바뀔 때 전송 시작) |
| `0x04` | R/W | `[16]` | `rw` (0: 쓰기, 1: 읽기) |
| | | `[15:8]` | 레지스터 주소 |
| | | `[7:0]` | 쓸 데이터 |
| `0x08` | R | `[10]` | `ack_err` |
| | | `[9]` | `done` (다음 전송 시작까지 유지) |
| | | `[8]` | `busy` |
| | | `[7:0]` | 읽은 데이터 |

## 트러블슈팅

### 1. BRAM 사용량 초과 (팀)

| 단계 | 내용 |
| --- | --- |
| Problem | BRAM이 50개 중 52개 필요해 사용률 104%로 초과 |
| Cause | MicroBlaze Local Memory 16개(64 KiB) + Frame Buffer 36개 |
| Action | Local Memory를 64 KiB에서 16 KiB로 줄여 BRAM 16개를 4개로 축소 |
| Result | 40.5개, 사용률 81%로 감소 (해결 당시 기준) |

### 2. 초록색 등고선

| 단계 | 내용 |
| --- | --- |
| Problem | 얼굴, 옷, 물체 경계에 초록색 띠가 생겨 크로마키 적용이 어려움 |
| Check | 컬러바는 정상이고, 밝기가 서서히 변하는 곳에서 띠가 발생 |
| Cause (추정) | RGB565를 RGB444로 자르면서 색이 채널당 16단계로 줄어, 단계가 바뀌는 경계가 띠로 보임 |
| Action | 디더링을 적용하자 띠가 줄어 추정을 뒷받침. 이후 입력도 YUV422로 변경 |
| Result | 등고선 완화 |

디더링을 적용하면서 Frame Buffer의 BRAM 사용량이 늘어, 메모리 구조도 함께 바꿨습니다.

| 단계 | 저장 비트 | BRAM |
| --- | --- | --- |
| RGB565를 RGB444로 자름 | 12비트 (버리는 4비트는 합성 때 제거) | 36 |
| 디더링 적용 | 16비트 (하위 비트까지 사용) | 48 |
| 메모리를 65536 + 11264로 분할 | 16비트 | 40 |

76,800칸을 32,768칸짜리 BRAM으로 채우면 세 번째 BRAM이 대부분 비게 됩니다. 나머지 11,264칸을 따로 떼어 BRAM 하나에 2비트씩 담아 낭비를 줄였습니다.

## 개발 환경

- Digilent Basys3 (Artix-7 XC7A35T), OV7670
- Vivado / Vitis 2020.2
- SystemVerilog, Verilog, C

Frame Buffer Reader와 Chromakey 수정 등 일부 RTL 코드와 이 README는 AI(Claude)의 도움을 받아 작성했습니다.