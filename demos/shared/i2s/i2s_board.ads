--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  Board settings for I2S demos. Connect a slave audio source to CK/WS/SD
--  below. The driver configures PLLI2S itself.

with STM32.I2S;

package I2S_Board is

   CK : constant STM32.Pin := (STM32.PB, 13);
   WS : constant STM32.Pin := (STM32.PB, 12);
   SD : constant STM32.Pin := (STM32.PB, 15);

   Buffer : STM32.I2S.Unsigned_16_Array (1 .. 256 * 64);

end I2S_Board;
