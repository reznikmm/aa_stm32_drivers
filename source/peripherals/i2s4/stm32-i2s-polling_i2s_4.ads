--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

package STM32.I2S.Polling_I2S_4 is

   procedure Configure
     (CK        : Pin;
      WS        : Pin;
      SD        : Pin;
      Frequency : Positive;
      Actual    : out Natural;
      Format    : Data_Format := Data_16;
      Standard  : I2S_Standard := Philips;
      Polarity  : Clock_Polarity := Idle_Low)
     with Pre =>
       CK in (PB, 13) | (PE, 12) | (PE, 2) and then
       WS in (PB, 12) | (PE, 11) | (PE, 4) and then
       SD in (PA, 1) | (PE, 6) | (PE, 14);
   --  Configure master receive with MCLK output disabled. Frequency is the
   --  stereo sample rate in Hz. The driver selects the PLLI2S settings and
   --  the I2S prescaler that give the closest rate (see STM32.I2S). Actual
   --  is the sample rate obtained, or 0 if the rate cannot be set up (or
   --  an asynchronous capture is active); nothing is changed then.
   --  PLLI2S is shared by all I2S peripherals: configuring a different rate
   --  on another one retunes it. Configure only while no transfer is active.

   procedure Configure
     (CK        : Pin;
      WS        : Pin;
      SD        : Pin;
      Frequency : Positive;
      Format    : Data_Format := Data_16;
      Standard  : I2S_Standard := Philips;
      Polarity  : Clock_Polarity := Idle_Low)
     with Pre =>
       CK in (PB, 13) | (PE, 12) | (PE, 2) and then
       WS in (PB, 12) | (PE, 11) | (PE, 4) and then
       SD in (PA, 1) | (PE, 6) | (PE, 14);
   --  Same as above, but the obtained sample rate is not reported.

   procedure Receive (Buffer : out Unsigned_16_Array)
     with Pre => Buffer'Length mod 2 = 0;
   --  Capture half-words, then stop the clocks. Length must contain complete
   --  stereo frames (a multiple of 2 for Data_16, or 4 for Data_24/32).
   --  Returns early on overrun; check Has_Error before using the buffer.
   --  Calls on this device must be serialized by the application.

   function Has_Error return Boolean;
   --  Overrun during the last capture. Reset at Configure/Receive.

end STM32.I2S.Polling_I2S_4;
