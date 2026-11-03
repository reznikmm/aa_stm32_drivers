--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with STM32.Alternative_Functions;
with STM32.Registers.RCC;
with STM32.Registers.SPI;

package body STM32.I2S.Polling_I2S_5 is

   package Implementation is new Polling_Implementation
     (Periph => STM32.Registers.SPI.SPI5_Periph,
      AF     => STM32.Alternative_Functions.I2S_5);

   ---------------
   -- Configure --
   ---------------

   procedure Configure
     (CK        : Pin;
      WS        : Pin;
      SD        : Pin;
      Frequency : Positive;
      Actual    : out Natural;
      Format    : Data_Format := Data_16;
      Standard  : I2S_Standard := Philips;
      Polarity  : Clock_Polarity := Idle_Low) is
   begin
      STM32.Registers.RCC.RCC_Periph.APB2ENR.SPI5EN := True;

      Implementation.Configure
        (CK, WS, SD, Frequency, Actual, Format, Standard, Polarity);
   end Configure;

   ---------------
   -- Configure --
   ---------------

   procedure Configure
     (CK        : Pin;
      WS        : Pin;
      SD        : Pin;
      Frequency : Positive;
      Format    : Data_Format := Data_16;
      Standard  : I2S_Standard := Philips;
      Polarity  : Clock_Polarity := Idle_Low)
   is
      Actual : Natural;
   begin
      Configure (CK, WS, SD, Frequency, Actual, Format, Standard, Polarity);
   end Configure;

   function Has_Error return Boolean renames Implementation.Has_Error;

   -------------
   -- Receive --
   -------------

   procedure Receive (Buffer : out Unsigned_16_Array) renames
     Implementation.Receive;

end STM32.I2S.Polling_I2S_5;
