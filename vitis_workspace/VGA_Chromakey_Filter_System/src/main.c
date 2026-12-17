#include "xparameters.h"
#include "xuartlite_l.h"
#include "sleep.h"
#include <stdint.h>
#include "driver/ov7670/ov7670.h"

#define UART_BT_BASE    XPAR_AXI_UARTLITE_MOBILE_BASEADDR   // 0x40600000 (블루투스)
#define VGA_BASE        XPAR_VGA_OV7670_0_S00_AXI_BASEADDR  // 0x44A00000
#define VGA_CONTROL     (*(volatile uint32_t *)(VGA_BASE))

#define FILTER_MASK     0x07   // [2:0] 필터
#define CHROMA_MASK     0x18   // [4:3] 크로마키 모드

#define BRIGHT_STEP     16

static void bt_puts(const char *s)
{
	while (*s)
		XUartLite_SendByte(UART_BT_BASE, *s++);
}

static void bt_put_hex(uint8_t v)
{
	const char *h = "0123456789ABCDEF";
	XUartLite_SendByte(UART_BT_BASE, h[v >> 4]);
	XUartLite_SendByte(UART_BT_BASE, h[v & 0xF]);
}

static void set_filter(uint32_t f)
{
	VGA_CONTROL = (VGA_CONTROL & CHROMA_MASK) | (f & FILTER_MASK);
}

static void set_chroma(uint32_t mode)
{
	VGA_CONTROL = (VGA_CONTROL & FILTER_MASK) | ((mode << 3) & CHROMA_MASK);
}

/* 진단: QVGA + RGB565 설정이 실제로 들어갔는지 확인
 * 기대값: 12=14 40=D0 0C=04 3E=19 72=11 73=F1 3A=04 */
static void cam_dump(void)
{
	static const uint8_t regs[] = {0x0A, 0x0B, 0x11, 0x12, 0x40, 0x0C, 0x3E, 0x72, 0x73, 0x3A, 0x17, 0x18, 0x32};
	uint8_t v;

	for (unsigned i = 0; i < sizeof(regs); i++) {
		bt_put_hex(regs[i]);
		XUartLite_SendByte(UART_BT_BASE, '=');
		if (OV7670_ReadReg(regs[i], &v) == 0)
			bt_put_hex(v);
		else
			bt_puts("ER");
		bt_puts((i % 4 == 3) ? "\r\n" : " ");
	}
	bt_puts("\r\n");
}

static int camera_start(void)
{
	uint8_t pid = 0, ver = 0;
	int retry;

	// XCLK 가 들어오고 카메라가 응답할 때까지 대기 (최대 약 2초)
	for (retry = 0; retry < 20; retry++) {
		if (OV7670_CheckID(&pid, &ver) == 0)
			break;
		usleep(100000);
	}
	bt_puts("PID=0x"); bt_put_hex(pid);
	bt_puts(" VER=0x"); bt_put_hex(ver);
	bt_puts("\r\n");

	if (retry == 20) {
		bt_puts("ERR SCCB: XCLK/wiring\r\n");
		return -1;
	}
	if (OV7670_Init() != 0) {
		bt_puts("ERR CAM INIT\r\n");
		return -1;
	}
	return 0;
}

int main(void)
{
	uint8_t rx_data;
	uint8_t hflip = 0, vflip = 0, lock = 0, cbar = 0;
	uint8_t bright = 120;
	int cam_ok;

	VGA_CONTROL = 0;
	cam_ok = (camera_start() == 0);
	bt_puts(cam_ok ? "READY\r\n" : "READY (no camera)\r\n");

	while (1) {
		if (XUartLite_IsReceiveEmpty(UART_BT_BASE))
			continue;

		rx_data = XUartLite_RecvByte(UART_BT_BASE);
		switch (rx_data) {
		/* ---------- VGA IP: 필터 [2:0] ---------- */
		case 'G': set_filter(1); break;   // gray
		case 'I': set_filter(2); break;   // invert
		case 'B': set_filter(3); break;   // blur
		case 'S': set_filter(4); break;
		case 'E': set_filter(5); break;
		case 'M': set_filter(6); break;

		/* ---------- VGA IP: 크로마키 [4:3] ---------- */
		case 'W': set_chroma(1); break;
		case 'X': set_chroma(2); break;
		case 'Y': set_chroma(3); break;

		case 'R': VGA_CONTROL = 0; break; // 필터 + 크로마키 off

		/* ---------- 카메라 (SCCB) ---------- */
		case 'H':
			hflip ^= 1;
			OV7670_FlipHorizontal(hflip);
			break;
		case 'V':
			vflip ^= 1;
			OV7670_FlipVertical(vflip);
			break;
		case '+':
			bright = (bright > 255 - BRIGHT_STEP) ? 255 : bright + BRIGHT_STEP;
			OV7670_SetBrightness(bright);
			break;
		case '-':
			bright = (bright < BRIGHT_STEP) ? 0 : bright - BRIGHT_STEP;
			OV7670_SetBrightness(bright);
			break;
		case 'L':   // 크로마키 전에 배경 비추고 고정
			lock ^= 1;
			OV7670_LockAuto(lock);
			break;
		case 'T':   // 컬러바 토글 (픽셀 경로 진단)
			cbar ^= 1;
			OV7670_ShowColorBar(cbar);
			break;
		case 'D':   // 레지스터 덤프
			cam_dump();
			break;
		case 'C':   // 카메라 재초기화
			cam_ok = (camera_start() == 0);
			hflip = vflip = lock = cbar = 0;
			bright = 120;
			break;

		default:
			continue;   // \r, \n 등은 무시
		}

		bt_puts("OK ");
		XUartLite_SendByte(UART_BT_BASE, rx_data);
		bt_puts("\r\n");
	}

	return 0;
}
