--  SPDX-FileCopyrightText: 2025-2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  Root package for low level STM32 drivers (UART, etc).

package STM32 is
   pragma Pure;

   type Port is (PA, PB, PC, PD, PE, PF, PG, PH, PI, PJ, PK);

   subtype Pin_Index is Natural range 0 .. 15;

   type Pin is record
      Port : STM32.Port;
      Pin  : STM32.Pin_Index;
   end record
     with Pack;

   type Bit is mod 2
     with Size => 1;

   type Pin_Array is array (Positive range <>) of Pin;

   type Alternative_Function_Code is range 0 .. 15;

end STM32;
