#include "ov7670.h"
#include "ov7670_reg.h"
#include "../sccb/sccb.h"
#include "sleep.h"

#define delay_ms(ms) usleep((ms) * 1000)

static int sccb_err;   // 마지막 Init 동안 발생한 SCCB 에러 개수

static void wr(uint8_t reg, uint8_t val)
{
	if (SCCB_Write(reg, val) != SCCB_OK)
		sccb_err++;
}

static uint8_t rd(uint8_t reg)
{
	uint8_t v = 0;
	if (SCCB_Read(reg, &v) != SCCB_OK)
		sccb_err++;
	return v;
}

static void config(const uint8_t params[][2])
{
	for (int i = 0; params[i][0] != 0xFF; i++) {
		wr(params[i][0], params[i][1]);
		delay_ms(1);
	}
}

static void set_frame_control(uint16_t hstart, uint16_t hstop, uint16_t vstart, uint16_t vstop)
{
	wr(REG_HSTART, (hstart >> 3) & 0xff);
	wr(REG_HSTOP,  (hstop  >> 3) & 0xff);
	wr(REG_HREF,   ((hstop & 0x7) << 3) | (hstart & 0x7));

	wr(REG_VSTART, (vstart >> 2) & 0xff);
	wr(REG_VSTOP,  (vstop  >> 2) & 0xff);
	wr(REG_VREF,   ((vstop & 0x3) << 2) | (vstart & 0x3));
}

int OV7670_CheckID(uint8_t *pid, uint8_t *ver)
{
	if (SCCB_Read(REG_PID, pid) != SCCB_OK) return -1;
	if (SCCB_Read(REG_VER, ver) != SCCB_OK) return -1;
	return (*pid == 0x76) ? 0 : -2;
}

int OV7670_Init(void)
{
	uint8_t t;

	sccb_err = 0;

	// ResetSW
	wr(REG_COM7, 0x80);
	delay_ms(30);
	config(defaults);
	delay_ms(10);

	// SetResolution(QVGA) - 320x240 (RTL ov7670_controller / framebuffer_reader 기준)
	config(RES_QVGA);
	set_frame_control(168, 24, 12, 492);

	// SetColorFormat(RGB565)
	t = rd(REG_COM7) & 0xFA;
	wr(REG_COM7, t | 0x04);
	t = rd(REG_COM15) & 0x0F;
	wr(REG_COM15, t | 0x10);
	delay_ms(10);

	// AutoExposureMode(1), AutoGainMode(1), WB 자동 (defaults 의 COM8=0xE7 유지)
	t = rd(REG_COM8);
	wr(REG_COM8, t | 0x07);

	OV7670_SetBrightness(120);

	// ShowColorBar(0), 필터는 FPGA 가 담당하므로 SpecialEffect 는 NORMAL 고정
	t = rd(REG_COM17);
	wr(REG_COM17, t & 0xF7);
	t = rd(REG_TSLB) & 0xCB;
	wr(REG_TSLB, t | 0x04);

	return sccb_err;
}

void OV7670_SetBrightness(uint8_t brightness)
{
	// REG_BRIGHT 는 부호-크기 형식 (STM32 코드 변환식 그대로)
	if (brightness >= 127)
		brightness = brightness - 127;
	else
		brightness = 255 - brightness;
	wr(REG_BRIGHT, brightness);
}

void OV7670_FlipHorizontal(uint8_t en)
{
	uint8_t t = rd(REG_MVFP);
	wr(REG_MVFP, en ? (t | 0x20) : (t & 0xDF));
}

void OV7670_FlipVertical(uint8_t en)
{
	uint8_t t = rd(REG_MVFP);
	wr(REG_MVFP, en ? (t | 0x10) : (t & 0xEF));
}

void OV7670_LockAuto(uint8_t lock)
{
	// COM8 [2]AGC [1]AWB [0]AEC. 끄면 센서는 마지막 게인/노출/WB 값을 유지함
	uint8_t t = rd(REG_COM8);
	wr(REG_COM8, lock ? (t & ~0x07) : (t | 0x07));
}

void OV7670_ShowColorBar(uint8_t en)
{
	uint8_t t = rd(REG_COM17);
	wr(REG_COM17, en ? (t | 0x08) : (t & 0xF7));
}

int OV7670_ReadReg(uint8_t reg, uint8_t *val)
{
	return SCCB_Read(reg, val);
}
