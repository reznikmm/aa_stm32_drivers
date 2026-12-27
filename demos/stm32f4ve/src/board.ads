--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  STM32_F4VE board (STM32F407VET6)

with STM32.Pins;

package Board
  with SPARK_Mode
is
   pragma Preelaborate;

   LED_1 : STM32.Pin renames STM32.Pins.PA6;
   LED_2 : STM32.Pin renames STM32.Pins.PA7;

   LED_On : constant STM32.Bit := 0;
   --  LEDs are connected to 3.3V, so they are on when the output is low

   Button : STM32.Pin renames STM32.Pins.PA0;

   Button_Pressed : constant STM32.Bit := 1;
   --  The button connects the pin to 3.3V

end Board;
