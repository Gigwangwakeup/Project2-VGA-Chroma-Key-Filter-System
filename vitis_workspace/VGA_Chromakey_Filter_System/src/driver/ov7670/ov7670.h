#ifndef SRC_OV7670_OV7670_H_
#define SRC_OV7670_OV7670_H_

#include <stdint.h>

/* STM32 OV7670.c 에서 필요한 것만 이식 (HAL I2C -> sccbip, HAL_Delay -> usleep) */

int  OV7670_CheckID(uint8_t *pid, uint8_t *ver);   // 0x0A=0x76 이면 0
int  OV7670_Init(void);                            // STM32 main.c 와 같은 초기화 순서
void OV7670_SetBrightness(uint8_t brightness);     // 0~255, 127 근처가 기본
void OV7670_FlipHorizontal(uint8_t en);
void OV7670_FlipVertical(uint8_t en);
void OV7670_LockAuto(uint8_t lock);
void OV7670_ShowColorBar(uint8_t en);              // 센서 내부 컬러바 (픽셀 경로 진단용)
int  OV7670_ReadReg(uint8_t reg, uint8_t *val);    // 진단용 레지스터 읽기                // 1: AEC/AGC/AWB 현재값으로 고정 (크로마키용)

#endif /* SRC_OV7670_OV7670_H_ */
