--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with Ada.Interrupts.Names;

with STM32.Registers.SPI;
with STM32.Alternative_Functions;
with STM32.Registers.RCC;

package body STM32.I2S.I2S_3 is

   package Implementation is new IRQ_Implementation
     (Periph => STM32.Registers.SPI.SPI3_Periph,
      AF     => STM32.Alternative_Functions.I2S_3,
      Interrupt => Ada.Interrupts.Names.SPI3_Interrupt,
      Priority  => Priority);

   function Has_Error return Boolean is (Implementation.Device.Has_Error);

   function Is_Busy return Boolean is (Implementation.Device.Is_Busy);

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
      if Is_Busy then
         Actual := 0;
         return;
      end if;

      STM32.Registers.RCC.RCC_Periph.APB1ENR.SPI3EN := True;

      Implementation.Common.Configure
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

   -------------------
   -- Start_Reading --
   -------------------

   procedure Start_Reading
     (Buffer : out Unsigned_16_Array;
      Done   : A0B.Callbacks.Callback) is
   begin
      Implementation.Device.Start_Reading (Buffer, Done);
   end Start_Reading;

end STM32.I2S.I2S_3;
