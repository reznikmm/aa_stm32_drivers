--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with Ada.Interrupts.Names;

with STM32.Alternative_Functions;
with STM32.DMA.Stream_2_5;
with STM32.Registers.RCC;
with STM32.Registers.SPI;

package body STM32.I2S.DMA_I2S_5 is

   package RX_Stream is new STM32.DMA.Stream_2_5 (Priority);

   package Implementation is new DMA_Implementation
     (Periph    => STM32.Registers.SPI.SPI5_Periph,
      Channel   => 7,
      AF        => STM32.Alternative_Functions.I2S_5,
      Interrupt => Ada.Interrupts.Names.SPI5_Interrupt,
      Priority  => Priority,
      RX_Stream => RX_Stream.Stream);

   function Is_Busy return Boolean is (Implementation.Device.Is_Busy);

   function Completed_Halves return Interfaces.Unsigned_32 is
     (Implementation.Device.Completed_Halves);

   function Has_Error return Boolean is
     (Implementation.Device.Has_Error or else RX_Stream.Has_Error);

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

      STM32.Registers.RCC.RCC_Periph.APB2ENR.SPI5EN := True;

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

   ------------
   -- Enable --
   ------------

   procedure Enable is
   begin
      Implementation.Enable;
   end Enable;

   ------------------------------
   -- Start_Continuous_Reading --
   ------------------------------

   procedure Start_Continuous_Reading
     (Buffer  : out Unsigned_16_Array;
      On_Half : A0B.Callbacks.Callback;
      Enable  : Boolean := True) is
   begin
      Implementation.Device.Start_Continuous_Reading
        (Buffer, On_Half, Enable);
   end Start_Continuous_Reading;

   -------------------
   -- Start_Reading --
   -------------------

   procedure Start_Reading
     (Buffer : out Unsigned_16_Array;
      Done   : A0B.Callbacks.Callback) is
   begin
      Implementation.Device.Start_Reading (Buffer, Done);
   end Start_Reading;

   ----------
   -- Stop --
   ----------

   procedure Stop is
   begin
      Implementation.Device.Stop;
   end Stop;

end STM32.I2S.DMA_I2S_5;
