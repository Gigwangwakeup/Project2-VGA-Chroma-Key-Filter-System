/* include */
#include "xparameters.h"
#include "xuartlite_l.h"
#include "sleep.h"
#include <stdint.h>
#include "driver/ov7670/ov7670.h"

/* define */
#define UART_BT_BASE    XPAR_AXI_UARTLITE_MOBILE_BASEADDR  // Bluetooth UART (0x40600000)
#define UART_PC_BASE    XPAR_AXI_UARTLITE_PC_BASEADDR	// 0x40610000U
#define VGA_BASE        XPAR_VGA_OV7670_0_S00_AXI_BASEADDR  // 0x44A00000
#define VGA_CONTROL     (*(volatile uint32_t *)(VGA_BASE))

#define FILTER_MASK     0x07u  // Filter selection in bits [2:0]
#define CHROMA_MASK     0x18u  // Chroma key mode in bits [4:3]

/* Added: set these 12-bit RGB threshold values before building. */
#define RGB_MAX_INIT    0x000u  // RGB max, register bits [16:5]
#define RGB_MIN_INIT    0x002u  // RGB min, register bits [28:17] last : 0x052
#define RGB_THRESHOLD_MASK 0xFFFu
#define RGB_MAX_SHIFT   5u
#define RGB_MIN_SHIFT   17u

#define BRIGHT_STEP     16

/* typedef */

/* variable declarations */

/* variable definitions */

/* function declarations */
static void bt_puts(const char *s);
static void bt_put_hex(uint8_t v);
static void pc_puts(const char *s);
static void pc_put_hex(uint8_t v);
static void set_filter(uint32_t f);
static void set_chroma(uint32_t mode);
static void cam_dump(void);
static int camera_start(UINTPTR uart_base);
int main(void);

/* function definitions */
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

static void pc_puts(const char *s)
{
   while (*s)
      XUartLite_SendByte(UART_PC_BASE, *s++);
}

static void pc_put_hex(uint8_t v)
{
   const char *h = "0123456789ABCDEF";
   XUartLite_SendByte(UART_PC_BASE, h[v >> 4]);
   XUartLite_SendByte(UART_PC_BASE, h[v & 0xF]);
}

static void set_filter(uint32_t f)
{
	VGA_CONTROL = (VGA_CONTROL & ~FILTER_MASK) | (f & FILTER_MASK);
}

static void set_chroma(uint32_t mode)
{
	VGA_CONTROL = (VGA_CONTROL & ~CHROMA_MASK) | ((mode << 3) & CHROMA_MASK);
}

/* Verify QVGA and RGB565 camera settings.
 * Expected: 12=14 40=D0 0C=04 3E=19 72=11 73=F1 3A=04. */
static void cam_dump(void)
{
   static const uint8_t regs[] = {0x0A, 0x0B, 0x11, 0x12, 0x40, 0x0C, 0x3E, 0x72, 0x73, 0x3A, 0x17, 0x18, 0x32,
                                  0x3D, 0x58};
   uint8_t v;

   pc_puts("\r\n");
   for (unsigned i = 0; i < sizeof(regs); i++) {
      pc_put_hex(regs[i]);
      XUartLite_SendByte(UART_PC_BASE, '=');
      if (OV7670_ReadReg(regs[i], &v) == 0)
         pc_put_hex(v);
      else
         pc_puts("ER");
      pc_puts((i % 4 == 3) ? "\r\n" : " ");
   }
   pc_puts("\r\nBUILD " __DATE__ " " __TIME__ "\r\n");
}
//static void cam_dump(void)
//{
////	static const uint8_t regs[] = {0x0A, 0x0B, 0x11, 0x12, 0x40, 0x0C, 0x3E, 0x72, 0x73, 0x3A, 0x17, 0x18, 0x32};
//	   static const uint8_t regs[] = {0x0A, 0x0B, 0x11, 0x12, 0x40, 0x0C, 0x3E, 0x72, 0x73, 0x3A, 0x17, 0x18, 0x32,
//	                                  0x3D, 0x58};
//	uint8_t v;
//
//	for (unsigned i = 0; i < sizeof(regs); i++) {
//		bt_put_hex(regs[i]);
//		XUartLite_SendByte(UART_BT_BASE, '=');
//		if (OV7670_ReadReg(regs[i], &v) == 0)
//			bt_put_hex(v);
//		else
//			bt_puts("ER");
//		bt_puts((i % 4 == 3) ? "\r\n" : " ");
//	}
//	bt_puts("\r\n");
//}

static int camera_start(UINTPTR uart_base)
{
	uint8_t pid = 0, ver = 0;
	int retry;
	/* Added: return camera diagnostics to the requesting UART. */
	void (*put_status)(const char *) = (uart_base == UART_PC_BASE) ? pc_puts : bt_puts;
	void (*put_hex)(uint8_t) = (uart_base == UART_PC_BASE) ? pc_put_hex : bt_put_hex;

	// Wait up to about two seconds for XCLK and a camera response.
	for (retry = 0; retry < 20; retry++) {
		if (OV7670_CheckID(&pid, &ver) == 0)
			break;
		usleep(100000);
	}
	put_status("PID=0x"); put_hex(pid);
	put_status(" VER=0x"); put_hex(ver);
	put_status("\r\n");

	if (retry == 20) {
		put_status("ERR SCCB: XCLK/wiring\r\n");
		return -1;
	}
	if (OV7670_Init() != 0) {
		put_status("ERR CAM INIT\r\n");
		return -1;
	}
	return 0;
}

int main(void)
{
	uint8_t rx_data;
	/* Added: track the command source and alternate UART polling. */
	UINTPTR rx_base;
	UINTPTR next_rx_base = UART_BT_BASE;
	uint8_t hflip = 0, vflip = 0, lock = 0, cbar = 0;
	uint8_t bright = 120;
	int cam_ok;

	/* Added: initialize both RGB threshold fields and disable filter/chroma key. */
	VGA_CONTROL = ((RGB_MAX_INIT & RGB_THRESHOLD_MASK) << RGB_MAX_SHIFT)
	            | ((RGB_MIN_INIT & RGB_THRESHOLD_MASK) << RGB_MIN_SHIFT);
	cam_ok = (camera_start(UART_BT_BASE) == 0);
	bt_puts(cam_ok ? "READY\r\n" : "READY (no camera)\r\n");

	while (1) {
		/* Added: poll both UARTs in turn and use the same command switch. */
		rx_base = next_rx_base;
		next_rx_base = (rx_base == UART_BT_BASE) ? UART_PC_BASE : UART_BT_BASE;
		if (XUartLite_IsReceiveEmpty(rx_base))
			continue;

		rx_data = XUartLite_RecvByte(rx_base);
		/* Forward each Mobile RX byte unchanged to PC TX. */
		if (rx_base == UART_BT_BASE)
			XUartLite_SendByte(UART_PC_BASE, rx_data);
		switch (rx_data) {
		/* VGA IP: filter selection in bits [2:0]. */
		case 'G': set_filter(1); break;   	// gray
		case 'I': set_filter(2); break;   	// invert
		case 'B': set_filter(3); break;   	// blur
		case 'S': set_filter(4); break;		// Sharpening
		case 'E': set_filter(5); break;		// Embossing
		case 'M': set_filter(6); break;		// Median
		case 'A': set_filter(7); break;		// Cartoon


		/* VGA IP: chroma key mode in bits [4:3]. */
		case 'W': set_chroma(1); break;		// White
		case 'X': set_chroma(2); break;		// Sky
		case 'Y': set_chroma(3); break;		// Beach

		case 'R': VGA_CONTROL &= ~(FILTER_MASK | CHROMA_MASK); break;  // Disable processing and keep RGB thresholds.

		/* Camera controls over SCCB. */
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
		case 'L':  // Lock auto settings after positioning the chroma key background.
			lock ^= 1;
			OV7670_LockAuto(lock);
			break;
		case 'T':  // Toggle color bars for pixel path diagnostics.
			cbar ^= 1;
			OV7670_ShowColorBar(cbar);
			break;
		case 'D':  // Dump camera registers.
			cam_dump();
			break;
		case 'C':  // Reinitialize the camera.
			cam_ok = (camera_start(rx_base) == 0);
			hflip = vflip = lock = cbar = 0;
			bright = 120;
			break;

		default:
			continue;  // Ignore unrecognized commands, including CR and LF.
		}

		/* Added: acknowledge recognized commands on their source UART. */
		if (rx_base == UART_PC_BASE) {
			pc_puts("OK ");
			XUartLite_SendByte(UART_PC_BASE, rx_data);
			pc_puts("\r\n");
		} else {
			bt_puts("OK ");
			XUartLite_SendByte(UART_BT_BASE, rx_data);
			bt_puts("\r\n");
		}
	}

	return 0;
}
