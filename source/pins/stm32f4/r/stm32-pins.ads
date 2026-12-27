--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  GPIO pins available on 64-pin packages (STM32F4xxR).

package STM32.Pins is
   pragma Pure;
   pragma SPARK_Mode (On);

   PA0, PA1, PA2, PA3, PA4, PA5, PA6, PA7,
   PA8, PA9, PA10, PA11, PA12, PA13, PA14, PA15 : constant Pin;

   PB0, PB1, PB2, PB3, PB4, PB5, PB6, PB7,
   PB8, PB9, PB10, PB11, PB12, PB13, PB14, PB15 : constant Pin;

   PC0, PC1, PC2, PC3, PC4, PC5, PC6, PC7,
   PC8, PC9, PC10, PC11, PC12, PC13, PC14, PC15 : constant Pin;

   PD2 : constant Pin;

   PH0, PH1 : constant Pin;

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

   PD2  : constant Pin := STM32.PD2;

   PH0  : constant Pin := STM32.PH0;
   PH1  : constant Pin := STM32.PH1;

end STM32.Pins;
