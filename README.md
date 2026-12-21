# Project-2-VGA-Chroma-Key-Filter-System

Basys3 FPGA와 OV7670 카메라를 이용한 실시간 영상 필터, 크로마키 및 4컷 포토부스 시스템입니다. MicroBlaze에서 SCCB로 카메라를 초기화하고 AXI4-Lite 레지스터를 통해 영상 처리 모드를 제어합니다.

## 1. 실행 환경

- Xilinx Vivado 2020.2 및 Vitis 2020.2
- Digilent Basys3 (Artix-7 `xc7a35tcpg236-1`), OV7670 카메라, VGA 모니터
- PC USB-JTAG/UART 연결, 선택 사항으로 Bluetooth UART 모듈과 녹색 배경
- 포토부스 사용 시 VGA-to-HDMI 변환기, HDMI USB 캡처보드, Python 3

## 2. 주요 파일

| 파일 또는 디렉토리 | 역할 |
| --- | --- |
| [CH1_VGA_Chroma_Key_Filter_System.xpr](CH1_VGA_Chroma_Key_Filter_System/CH1_VGA_Chroma_Key_Filter_System.xpr) | Vivado 프로젝트 실행 파일 |
| [Chroma_Key_Filter.xdc](CH1_VGA_Chroma_Key_Filter_System/Chroma_Key_Filter.xdc) | Basys3 핀 제약 조건 |
| [ip_repo/](ip_repo/) | 사용자 정의 IP 저장소 |
| [VGA_OV7670_top.sv](ip_repo/VGA_OV7670_1.0/hdl/VGA_OV7670_top.sv) | 영상 수신, 프레임버퍼, YUV 변환, 크로마키 및 필터 RTL |
| [VGA_OV7670_v1_0_S00_AXI.v](ip_repo/VGA_OV7670_1.0/hdl/VGA_OV7670_v1_0_S00_AXI.v) | AXI4-Lite 모드 및 임계값 제어 레지스터 |
| [bg_sky.mem](ip_repo/VGA_OV7670_1.0/hdl/bg_sky.mem), [bg_beach.mem](ip_repo/VGA_OV7670_1.0/hdl/bg_beach.mem) | 크로마키 배경 이미지 |
| [VGA_Chroma_Key_wrapper.xsa](CH1_VGA_Chroma_Key_Filter_System/xsa/VGA_Chroma_Key_wrapper.xsa) | Vitis용 하드웨어 플랫폼 |
| [vitis_workspace/](vitis_workspace/) | Vitis 작업 공간 |
| [chromakey_filter/src/main.c](vitis_workspace/chromakey_filter/src/main.c) | MicroBlaze 제어 프로그램 |
| [driver/ov7670/ov7670.c](vitis_workspace/chromakey_filter/src/driver/ov7670/ov7670.c) | OV7670 SCCB 초기화 및 제어 드라이버 |
| [photobooth_sw/](CH1_VGA_Chroma_Key_Filter_System/photobooth_sw/) | PC용 4컷 포토부스 앱 |

영상 처리 경로는 다음과 같습니다.

```mermaid
flowchart LR
    CAM[OV7670 QVGA YUV422] --> FB[Frame Buffer]
    FB --> RGB[YUV to RGB444]
    RGB --> CK[Chroma Key]
    CK --> FILTER[Pixel / 3x3 Filter]
    FILTER --> VGA[VGA 640x480]
    MB[MicroBlaze] -->|SCCB| CAM
    MB -->|AXI4-Lite| CK
    MB -->|AXI4-Lite| FILTER
```

## 3. 하드웨어 연결

카메라 신호를 아래 XDC 핀 배치에 맞춰 연결합니다. 카메라 전원 및 GND는 사용 중인 모듈의 전원 사양에 맞추고 Basys3와 공통 GND를 사용합니다.

| OV7670 신호 | Basys3 PMOD | FPGA 포트 |
| --- | --- | --- |
| SIOD | JA1 | `io_siod` |
| SIOC | JA2 | `o_sioc` |
| VSYNC | JB2 | `i_cam_vsync` |
| HREF | JB8 | `i_cam_href` |
| XCLK | JB9 | `o_clk_25` |
| PCLK | JB10 | `i_cam_clk` |
| D7, D5, D3, D1 | JC1, JC2, JC3, JC4 | `i_cam_data[7,5,3,1]` |
| D6, D4, D2, D0 | JC7, JC8, JC9, JC10 | `i_cam_data[6,4,2,0]` |

- Basys3 VGA 커넥터를 모니터에 연결합니다.
- PC 제어용으로 Basys3 USB-UART를 사용합니다.
- Bluetooth 모듈을 사용하는 경우 RX를 JB3 (`o_tx`), TX를 JB4 (`i_rx`)에 연결합니다.

## 4. Vivado 실행

1. Vivado 2020.2에서 `CH1_VGA_Chroma_Key_Filter_System/CH1_VGA_Chroma_Key_Filter_System.xpr`을 엽니다.
2. **Settings > IP > Repository**에서 프로젝트 최상위의 `ip_repo` 경로를 확인합니다.
3. **Open Block Design**에서 `VGA_Chroma_Key`를 열고 **Validate Design**을 실행합니다. Top 모듈은 `VGA_Chroma_Key_wrapper`입니다.
4. RTL 또는 IP 변경 후에는 **Report IP Status**를 확인하고 필요한 경우 IP를 갱신한 뒤 **Generate Output Products**를 실행합니다. 배경 MEM 파일과 `ila_0` IP가 포함되어 있는지 확인합니다.
5. **Run Synthesis > Run Implementation > Generate Bitstream** 순서로 실행합니다.
6. **File > Export > Export Hardware**에서 **Include bitstream**을 선택하고 `CH1_VGA_Chroma_Key_Filter_System/xsa/VGA_Chroma_Key_wrapper.xsa`로 내보냅니다.

기존 비트스트림이 필요한 경우 아래 경로를 사용합니다.

```text
CH1_VGA_Chroma_Key_Filter_System/
└── CH1_VGA_Chroma_Key_Filter_System.runs/impl_1/VGA_Chroma_Key_wrapper.bit
```

## 5. Vitis 실행 (MicroBlaze)

1. Vitis 2020.2를 실행하고 저장소의 `vitis_workspace`를 Workspace로 지정합니다.
2. `VGA_Chroma_Key_wrapper` 플랫폼과 `chromakey_filter` 애플리케이션을 선택합니다.
3. Vivado에서 하드웨어를 다시 생성했다면 플랫폼의 **Update Hardware Specification**에서 새 `VGA_Chroma_Key_wrapper.xsa`를 선택하고 플랫폼을 빌드합니다. 작업 경로가 바뀌어 플랫폼 참조 오류가 발생하면 현재 저장소의 플랫폼 경로로 다시 지정합니다.
4. 애플리케이션을 빌드합니다. Debug 구성의 ELF 경로는 `vitis_workspace/chromakey_filter/Debug/chromakey_filter.elf`입니다.
5. Basys3를 USB로 연결한 뒤 Vitis에서 **Program FPGA**로 해당 bitstream을 다운로드합니다.
6. `chromakey_filter`를 **Run As > Launch on Hardware (Single Application Debug)**로 실행해 MicroBlaze에 ELF를 다운로드합니다.
7. 정상 초기화 시 카메라 영상이 VGA에 표시됩니다. 초기 `PID`, `VER`, `READY` 메시지는 Mobile UART에서 확인할 수 있습니다.

> [!IMPORTANT]
> 현재 `chromakey_filter`의 카메라 드라이버는 QVGA(320×240), YUV422로 초기화합니다. RTL의 framebuffer_reader와 일치하는 설정입니다. `VGA_Chromakey_Filter_System` 애플리케이션 및 `OV7670_settings_STM32`는 이전 또는 별도 카메라 설정용 프로젝트이므로 위 실행 경로에서는 `chromakey_filter`를 사용합니다.

## 6. 필터 및 크로마키 조작

PC 시리얼 터미널 또는 Bluetooth UART 앱에서 **9600 baud, 8 data bits, no parity, 1 stop bit (8N1)**로 연결하고 대문자 명령을 한 글자씩 전송합니다. 인식된 명령에는 `OK <명령>` 응답이 반환됩니다.

| 명령 | 기능 | 모드 값 |
| --- | --- | --- |
| `R` | 필터 및 크로마키 해제 | Filter 0 / Chroma 0 |
| `G` | Grayscale | Filter 1 |
| `I` | Invert | Filter 2 |
| `B` | Gaussian Blur | Filter 3 |
| `S` | Sharpen | Filter 4 |
| `E` | Color Embossing | Filter 5 |
| `M` | Median | Filter 6 |
| `A` | Cartoon | Filter 7 |
| `W` | 흰색 배경 | Chroma 1 |
| `X` | 하늘 배경 | Chroma 2 |
| `Y` | 해변 배경 | Chroma 3 |
| `H` / `V` | 좌우 / 상하 반전 | Camera |
| `+` / `-` | 밝기 증가 / 감소 | Camera |
| `L` | 자동 노출·게인·화이트밸런스 잠금 전환 | Camera |
| `T` | 컬러바 전환 | Camera |
| `D` | 카메라 레지스터 출력 (PC UART) | Camera |
| `C` | 카메라 재초기화 | Camera |

필터와 크로마키는 함께 사용할 수 있습니다. 예를 들어 `X`를 전송한 다음 `A`를 전송하면 하늘 배경에 Cartoon 필터를 적용합니다.

### 크로마키 임계값 설정

`vitis_workspace/chromakey_filter/src/main.c`의 `RGB_MIN_INIT` 초기값은 `0x002`입니다. RTL은 초록색 채널의 최소 밝기와 다른 채널 대비 초록색의 차이를 검사합니다.

| AXI 레지스터 `slv_reg0` | 기능 |
| --- | --- |
| `[2:0]` | 필터 선택 |
| `[4:3]` | 크로마키 선택 |
| `[16:5]` | RGB 최대값 전달 필드 (현재 초록색 판정에서는 미사용) |
| `[28:17]` | RGB 최소값 전달 필드 (`i_rgb_min[7:4]` = 최소 G, `i_rgb_min[3:0]` = 최소 G 차이) |

임계값 변경 시 `RGB_MIN_INIT`을 조정하고 Vitis 애플리케이션을 다시 빌드 및 다운로드합니다. 녹색 배경을 설치한 뒤 `L`로 자동 설정을 잠그고 `W`, `X`, `Y`를 테스트합니다.

## 7. PC 4컷 포토부스 실행 (선택)

영상 연결은 `Basys3 VGA → VGA-to-HDMI → HDMI USB Capture → PC` 순서입니다. PC 앱의 현재 원본 해상도 설정은 320×240입니다.

저장소 최상위에서 PowerShell을 실행합니다.

```powershell
cd CH1_VGA_Chroma_Key_Filter_System/photobooth_sw
python -m pip install -r requirements.txt
python main.py --fake
```

`--fake` 실행으로 촬영 및 저장 동작을 확인한 뒤 앱을 종료합니다. 실제 캡처보드를 연결하고 다음을 실행합니다.

```powershell
python calibrate.py --list
```

`config.yaml`의 `capture.device`를 실제 캡처 장치 번호로 지정합니다. 다음 명령으로 캡처 영역을 보정합니다.

```powershell
python calibrate.py
```

자동 영역 설정은 `A`, 수동 영역 선택은 `D`, 저장은 `S` 키를 사용합니다. 보정 후 실행합니다.

```powershell
python main.py
```

| 키 | 동작 |
| --- | --- |
| Space | 촬영 시작 / 저장 후 대기 화면으로 이동 |
| 방향키 | 프레임 테마 선택 |
| Enter | 결과 저장 |
| R | 다시 촬영 |
| Esc | 취소 / 종료 |
| F11 | 전체 화면 전환 |

촬영 이미지와 합성된 4컷 이미지는 `photobooth_sw/output/`의 세션별 폴더에 저장됩니다. 자세한 앱 설정은 [포토부스 README](CH1_VGA_Chroma_Key_Filter_System/photobooth_sw/README.md)를 참고합니다.

## 8. 문제 해결

| 증상 | 확인 사항 |
| --- | --- |
| Vivado IP를 찾을 수 없음 | `ip_repo` 경로, IP Status, Output Products 재생성 |
| `ERR SCCB: XCLK/wiring` | XCLK, SIOD, SIOC, 카메라 전원 및 GND 연결 확인 후 `C` 전송 |
| VGA 영상 없음 | VGA 연결, bitstream 및 ELF 다운로드, 카메라 PCLK/HREF/VSYNC 확인 |
| 색상이 이상함 | 현재 Vitis 드라이버의 YUV422 설정 및 RTL YUV 변환 경로 확인. `T`로 컬러바 테스트 |
| UART 명령 응답 없음 | COM 포트, 9600 8N1 설정, MicroBlaze 실행 및 UART 연결 확인 |
| 배경 이미지 미표시 | `bg_sky.mem`, `bg_beach.mem` 포함 여부와 크로마키 모드 및 임계값 확인 |
| 캡처보드 영상 없음 | `python calibrate.py --list`, `capture.device`, 캡처 해상도 및 케이블 확인 |
