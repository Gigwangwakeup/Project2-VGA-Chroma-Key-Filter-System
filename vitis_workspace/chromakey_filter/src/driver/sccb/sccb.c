/* include */
#include "sccb.h"

/* define */
#define SCCB_TIMEOUT 1000000u

/* typedef */

/* variable declarations */

/* variable definitions */

/* function declarations */
static int sccb_xfer(uint8_t rw, uint8_t reg, uint8_t wdata, uint8_t *rdata);

/* function definitions */
static int sccb_xfer(uint8_t rw, uint8_t reg, uint8_t wdata, uint8_t *rdata)
{
	uint32_t to;

	SCCB->TX   = ((uint32_t)rw << 16) | ((uint32_t)reg << 8) | wdata;
	SCCB->CTRL = 1;
	SCCB->CTRL = 0;   // A rising edge starts the transfer.

	// The RTL detects the start edge after three synchronizer flip-flops. A few clocks later, busy is 1 and done is 0.
	// Wait for busy to rise first because done can still be set from the previous transfer.
	// A transfer takes several hundred microseconds, so polling can catch busy.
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
