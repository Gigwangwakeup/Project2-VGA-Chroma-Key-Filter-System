#include "sccb.h"

#define SCCB_TIMEOUT 1000000u

static int sccb_xfer(uint8_t rw, uint8_t reg, uint8_t wdata, uint8_t *rdata)
{
	uint32_t to;

	SCCB->TX   = ((uint32_t)rw << 16) | ((uint32_t)reg << 8) | wdata;
	SCCB->CTRL = 1;
	SCCB->CTRL = 0;   // 0->1 에지로 전송 시작

	// RTL: start 는 3FF 동기화 후 에지 검출 -> 몇 클럭 뒤 busy=1, done=0.
	// 이전 전송의 done 이 그때까지 남아 있으므로 done 이 아니라 busy 상승을 먼저 기다림.
	// (전송 1회 = 수백 us 라 busy 를 놓칠 일 없음)
	to = SCCB_TIMEOUT;
	while (!(SCCB->STATUS & SCCB_ST_BUSY) && --to)
		;
	if (!to)
		return SCCB_ERR_TIMEOUT;

	to = SCCB_TIMEOUT;
	while ((SCCB->STATUS & SCCB_ST_BUSY) && --to)
		;
	if (!to)
		return SCCB_ERR_TIMEOUT;

	if (SCCB->STATUS & SCCB_ST_ACKERR)
		return SCCB_ERR_ACK;

	if (rdata)
		*rdata = (uint8_t)(SCCB->STATUS & 0xFF);
	return SCCB_OK;
}

int SCCB_Write(uint8_t reg, uint8_t val)
{
	return sccb_xfer(0, reg, val, 0);
}

int SCCB_Read(uint8_t reg, uint8_t *val)
{
	return sccb_xfer(1, reg, 0, val);
}
