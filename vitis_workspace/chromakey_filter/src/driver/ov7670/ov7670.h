#ifndef SRC_OV7670_OV7670_H_
#define SRC_OV7670_OV7670_H_

/* include */
#include <stdint.h>

/* define */

/* typedef */

/* variable declarations */

/* function declarations */
/* Port the required functions from STM32 OV7670.c, using sccbip for HAL I2C and usleep for HAL_Delay. */

int  OV7670_CheckID(uint8_t *pid, uint8_t *ver);   // Return 0 if register 0x0A contains 0x76.
int  OV7670_Init(void);                            // Use the initialization sequence from STM32 main.c.
void OV7670_SetBrightness(uint8_t brightness);     // Range: 0 to 255. Default is around 127.
void OV7670_FlipHorizontal(uint8_t en);
void OV7670_FlipVertical(uint8_t en);
void OV7670_LockAuto(uint8_t lock);  // Set to 1 to hold the current AEC, AGC, and AWB values for chroma keying.
void OV7670_ShowColorBar(uint8_t en);              // Enable the sensor color bars for pixel path diagnostics.
int  OV7670_ReadReg(uint8_t reg, uint8_t *val);    // Read a register for diagnostics.

#endif /* SRC_OV7670_OV7670_H_ */
