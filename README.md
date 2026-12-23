# VGA Chroma Key & Filter System

Basys3 FPGA에서 OV7670 카메라 영상을 실시간으로 처리해 VGA로 출력하는 6인 팀 프로젝트입니다.
초록 배경을 흰색, 하늘, 해변으로 바꾸고 필터 7종을 적용하며, 휴대폰 블루투스로 제어합니다.

> [팀 원본 저장소](https://github.com/Park-Yul/Project2-VGA-Chroma-Key-Filter-System)의 Fork입니다. 실행 방법과 핀 배치는 원본 README에 있습니다.

- 발표 자료: [VGA_Chroma_Key_Filter_System_v1_blog.pptx](VGA_Chroma_Key_Filter_System_v1_blog.pptx)
- 데모 영상: https://youtu.be/2BxC12OzazU
- 팀 블로그: https://hw-sw-connection.tistory.com/84
- 홈페이지: https://gigwangwakeup.github.io/

## 담당 역할

| 구분 | 내용 |
| --- | --- |
| SCCB | OV7670 레지스터를 읽고 쓰는 통신 모듈 작성 |
| TOP 작업 | 모듈을 연결하면서 틀린 부분을 고치고, 크로마키 등 부족한 부분을 보완 |
| 배경 저장 방식 제안 | 부족한 BRAM 대신 LUT 로직으로 배경 2장 구현 |
| 화질 개선 | 디더링과 YUV422로 초록 등고선 완화, 프레임 버퍼 분할로 BRAM 절약 |

IP 통합, 영상 필터, 크로마키 초기 구현, 펌웨어(C)는 다른 팀원이 맡았습니다.
VGA Decoder, OV7670 Controller, Pipeline은 교육 과정에서 만든 모듈입니다.

## 시스템 구조

![시스템 구조](images/slide07.png)

## SCCB

![SCCB](images/slide13.png)

## 핵심 설계: 배경은 메모리 대신 로직으로

![핵심 설계](images/slide31.png)

## 트러블슈팅

### 1. BRAM 104% 초과 (팀)

![BRAM 초과](images/slide28.png)
![BRAM 해결](images/slide29.png)

### 2. 초록 등고선

![초록 등고선](images/slide30.png)

## 개발 환경

Basys3 (Artix-7), OV7670, Vivado / Vitis 2020.2, SystemVerilog, Verilog, C

일부 RTL 코드(디더링, 프레임 버퍼 분할, 크로마키 수정)와 발표 자료, README 작성에 AI(Claude)를 활용했습니다.
