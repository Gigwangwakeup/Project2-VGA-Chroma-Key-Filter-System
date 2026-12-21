#ifndef SRC_DRIVER_SCCB_SCCB_H_
#define SRC_DRIVER_SCCB_SCCB_H_

/* include */
#include <stdint.h>
#include "xparameters.h"

/* define */
/* sccbip_0 (S00_AXI) is mapped at 0x44A1_0000. */
#define SCCB_BASEADDR XPAR_SCCBIP_0_S00_AXI_BASEADDR   // 0x44A10000

#define SCCB ((SCCB_Typedef *) SCCB_BASEADDR)

#define SCCB_ST_BUSY    (1u << 8)
#define SCCB_ST_DONE    (1u << 9)
#define SCCB_ST_ACKERR  (1u << 10)

#define SCCB_OK          0
#define SCCB_ERR_ACK    -1
#define SCCB_ERR_TIMEOUT -2

/* typedef */
typedef struct {
	volatile uint32_t CTRL;   // 0x00 [0] start (rising edge starts the transfer)
	volatile uint32_t TX;     // 0x04 [16] rw(1:read) [15:8] reg_addr [7:0] wr_data
	volatile uint32_t STATUS; // 0x08 [7:0] rd_data [8] busy [9] done [10] ack_err
	volatile uint32_t RSV;    // 0x0C unused
} SCCB_Typedef;

/* variable declarations */

/* function declarations */
int SCCB_Write(uint8_t reg, uint8_t val);
int SCCB_Read(uint8_t reg, uint8_t *val);

#endif /* SRC_DRIVER_SCCB_SCCB_H_ */
