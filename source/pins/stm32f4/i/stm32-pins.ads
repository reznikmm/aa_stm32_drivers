--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  GPIO pins available on 176-pin packages (STM32F4xxI).

package STM32.Pins is
   pragma Pure;
   pragma SPARK_Mode (On);

   PA0, PA1, PA2, PA3, PA4, PA5, PA6, PA7,
   PA8, PA9, PA10, PA11, PA12, PA13, PA14, PA15 : constant Pin;

   PB0, PB1, PB2, PB3, PB4, PB5, PB6, PB7,
   PB8, PB9, PB10, PB11, PB12, PB13, PB14, PB15 : constant Pin;

   PC0, PC1, PC2, PC3, PC4, PC5, PC6, PC7,
   PC8, PC9, PC10, PC11, PC12, PC13, PC14, PC15 : constant Pin;

   PD0, PD1, PD2, PD3, PD4, PD5, PD6, PD7,
   PD8, PD9, PD10, PD11, PD12, PD13, PD14, PD15 : constant Pin;

   PE0, PE1, PE2, PE3, PE4, PE5, PE6, PE7,
   PE8, PE9, PE10, PE11, PE12, PE13, PE14, PE15 : constant Pin;

   PF0, PF1, PF2, PF3, PF4, PF5, PF6, PF7,
   PF8, PF9, PF10, PF11, PF12, PF13, PF14, PF15 : constant Pin;

   PG0, PG1, PG2, PG3, PG4, PG5, PG6, PG7,
   PG8, PG9, PG10, PG11, PG12, PG13, PG14, PG15 : constant Pin;

   PH0, PH1, PH2, PH3, PH4, PH5, PH6, PH7,
   PH8, PH9, PH10, PH11, PH12, PH13, PH14, PH15 : constant Pin;

   PI0, PI1, PI2, PI3, PI4, PI5, PI6, PI7,
   PI8, PI9, PI10, PI11 : constant Pin;

private

   PA0  : constant Pin := STM32.PA0;
   PA1  : constant Pin := STM32.PA1;
   PA2  : constant Pin := STM32.PA2;
   PA3  : constant Pin := STM32.PA3;
   PA4  : constant Pin := STM32.PA4;
   PA5  : constant Pin := STM32.PA5;
   PA6  : constant Pin := STM32.PA6;
   PA7  : constant Pin := STM32.PA7;
   PA8  : constant Pin := STM32.PA8;
   PA9  : constant Pin := STM32.PA9;
   PA10 : constant Pin := STM32.PA10;
   PA11 : constant Pin := STM32.PA11;
   PA12 : constant Pin := STM32.PA12;
   PA13 : constant Pin := STM32.PA13;
   PA14 : constant Pin := STM32.PA14;
   PA15 : constant Pin := STM32.PA15;

   PB0  : constant Pin := STM32.PB0;
   PB1  : constant Pin := STM32.PB1;
   PB2  : constant Pin := STM32.PB2;
   PB3  : constant Pin := STM32.PB3;
   PB4  : constant Pin := STM32.PB4;
   PB5  : constant Pin := STM32.PB5;
   PB6  : constant Pin := STM32.PB6;
   PB7  : constant Pin := STM32.PB7;
   PB8  : constant Pin := STM32.PB8;
   PB9  : constant Pin := STM32.PB9;
   PB10 : constant Pin := STM32.PB10;
   PB11 : constant Pin := STM32.PB11;
   PB12 : constant Pin := STM32.PB12;
   PB13 : constant Pin := STM32.PB13;
   PB14 : constant Pin := STM32.PB14;
   PB15 : constant Pin := STM32.PB15;

   PC0  : constant Pin := STM32.PC0;
   PC1  : constant Pin := STM32.PC1;
   PC2  : constant Pin := STM32.PC2;
   PC3  : constant Pin := STM32.PC3;
   PC4  : constant Pin := STM32.PC4;
   PC5  : constant Pin := STM32.PC5;
   PC6  : constant Pin := STM32.PC6;
   PC7  : constant Pin := STM32.PC7;
   PC8  : constant Pin := STM32.PC8;
   PC9  : constant Pin := STM32.PC9;
   PC10 : constant Pin := STM32.PC10;
   PC11 : constant Pin := STM32.PC11;
   PC12 : constant Pin := STM32.PC12;
   PC13 : constant Pin := STM32.PC13;
   PC14 : constant Pin := STM32.PC14;
   PC15 : constant Pin := STM32.PC15;

   PD0  : constant Pin := STM32.PD0;
   PD1  : constant Pin := STM32.PD1;
   PD2  : constant Pin := STM32.PD2;
   PD3  : constant Pin := STM32.PD3;
   PD4  : constant Pin := STM32.PD4;
   PD5  : constant Pin := STM32.PD5;
   PD6  : constant Pin := STM32.PD6;
   PD7  : constant Pin := STM32.PD7;
   PD8  : constant Pin := STM32.PD8;
   PD9  : constant Pin := STM32.PD9;
   PD10 : constant Pin := STM32.PD10;
   PD11 : constant Pin := STM32.PD11;
   PD12 : constant Pin := STM32.PD12;
   PD13 : constant Pin := STM32.PD13;
   PD14 : constant Pin := STM32.PD14;
   PD15 : constant Pin := STM32.PD15;

   PE0  : constant Pin := STM32.PE0;
   PE1  : constant Pin := STM32.PE1;
   PE2  : constant Pin := STM32.PE2;
   PE3  : constant Pin := STM32.PE3;
   PE4  : constant Pin := STM32.PE4;
   PE5  : constant Pin := STM32.PE5;
   PE6  : constant Pin := STM32.PE6;
   PE7  : constant Pin := STM32.PE7;
   PE8  : constant Pin := STM32.PE8;
   PE9  : constant Pin := STM32.PE9;
   PE10 : constant Pin := STM32.PE10;
   PE11 : constant Pin := STM32.PE11;
   PE12 : constant Pin := STM32.PE12;
   PE13 : constant Pin := STM32.PE13;
   PE14 : constant Pin := STM32.PE14;
   PE15 : constant Pin := STM32.PE15;

   PF0  : constant Pin := STM32.PF0;
   PF1  : constant Pin := STM32.PF1;
   PF2  : constant Pin := STM32.PF2;
   PF3  : constant Pin := STM32.PF3;
   PF4  : constant Pin := STM32.PF4;
   PF5  : constant Pin := STM32.PF5;
   PF6  : constant Pin := STM32.PF6;
   PF7  : constant Pin := STM32.PF7;
   PF8  : constant Pin := STM32.PF8;
   PF9  : constant Pin := STM32.PF9;
   PF10 : constant Pin := STM32.PF10;
   PF11 : constant Pin := STM32.PF11;
   PF12 : constant Pin := STM32.PF12;
   PF13 : constant Pin := STM32.PF13;
   PF14 : constant Pin := STM32.PF14;
   PF15 : constant Pin := STM32.PF15;

   PG0  : constant Pin := STM32.PG0;
   PG1  : constant Pin := STM32.PG1;
   PG2  : constant Pin := STM32.PG2;
   PG3  : constant Pin := STM32.PG3;
   PG4  : constant Pin := STM32.PG4;
   PG5  : constant Pin := STM32.PG5;
   PG6  : constant Pin := STM32.PG6;
   PG7  : constant Pin := STM32.PG7;
   PG8  : constant Pin := STM32.PG8;
   PG9  : constant Pin := STM32.PG9;
   PG10 : constant Pin := STM32.PG10;
   PG11 : constant Pin := STM32.PG11;
   PG12 : constant Pin := STM32.PG12;
   PG13 : constant Pin := STM32.PG13;
   PG14 : constant Pin := STM32.PG14;
   PG15 : constant Pin := STM32.PG15;

   PH0  : constant Pin := STM32.PH0;
   PH1  : constant Pin := STM32.PH1;
   PH2  : constant Pin := STM32.PH2;
   PH3  : constant Pin := STM32.PH3;
   PH4  : constant Pin := STM32.PH4;
   PH5  : constant Pin := STM32.PH5;
   PH6  : constant Pin := STM32.PH6;
   PH7  : constant Pin := STM32.PH7;
   PH8  : constant Pin := STM32.PH8;
   PH9  : constant Pin := STM32.PH9;
   PH10 : constant Pin := STM32.PH10;
   PH11 : constant Pin := STM32.PH11;
   PH12 : constant Pin := STM32.PH12;
   PH13 : constant Pin := STM32.PH13;
   PH14 : constant Pin := STM32.PH14;
   PH15 : constant Pin := STM32.PH15;

   PI0  : constant Pin := STM32.PI0;
   PI1  : constant Pin := STM32.PI1;
   PI2  : constant Pin := STM32.PI2;
   PI3  : constant Pin := STM32.PI3;
   PI4  : constant Pin := STM32.PI4;
   PI5  : constant Pin := STM32.PI5;
   PI6  : constant Pin := STM32.PI6;
   PI7  : constant Pin := STM32.PI7;
   PI8  : constant Pin := STM32.PI8;
   PI9  : constant Pin := STM32.PI9;
   PI10 : constant Pin := STM32.PI10;
   PI11 : constant Pin := STM32.PI11;

end STM32.Pins;
