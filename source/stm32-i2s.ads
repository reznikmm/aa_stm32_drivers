--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with Interfaces;
with System;

private with Ada.Interrupts;
private with A0B.Callbacks;
private with STM32.DMA;
private with STM32.Registers.SPI;

package STM32.I2S is

   type Data_Format is (Data_16, Data_24, Data_32);
   --  Data_16 uses 16-bit channel slots; the others use 32-bit slots.

   type I2S_Standard is (Philips, MSB_Justified, LSB_Justified);
   type Clock_Polarity is (Idle_Low, Idle_High);

   subtype Unsigned_16_Index is Positive range 1 .. 32_767;

   type Unsigned_16_Array is array (Unsigned_16_Index range <>)
     of Interfaces.Unsigned_16;
   --  Raw half-words in wire order: left then right for Data_16.
   --  Two half-words for each channel (MSB first then LSB): for Data_24 and
   --  Data_32. In Data_24 the low eight bits of the second half-word are
   --  padding.

private

   procedure Configure_Clock
     (Frequency  : Positive;
      Frame_Bits : Positive;
      Divider    : out Natural;
      Actual     : out Natural);
   --  Find PLLI2S settings and an I2S prescaler (Divider = 2 * I2SDIV + ODD,
   --  4 .. 511) giving the sample rate closest to Frequency, where each
   --  stereo frame takes Frame_Bits bits. Program PLLI2S unless it already
   --  runs with the same settings. Actual is the resulting sample rate in Hz.
   --  If no setting is possible, nothing is changed and Divider and Actual
   --  are 0.

   procedure Clear_Receiver
     (Periph : in out STM32.Registers.SPI.SPI_Peripheral);

   generic
      Periph : in out STM32.Registers.SPI.SPI_Peripheral;

      with function AF
        (Port : STM32.Port;
         Pin  : STM32.Pin_Index) return Alternative_Function_Code;

   package Polling_Implementation is

      procedure Configure
        (CK        : Pin;
         WS        : Pin;
         SD        : Pin;
         Frequency : Positive;
         Actual    : out Natural;
         Format    : Data_Format;
         Standard  : I2S_Standard;
         Polarity  : Clock_Polarity);

      procedure Receive (Buffer : out Unsigned_16_Array);

      function Has_Error return Boolean;

   private
      Error : Boolean := False;
   end Polling_Implementation;

   generic
      Periph    : in out STM32.Registers.SPI.SPI_Peripheral;
      Interrupt : Ada.Interrupts.Interrupt_ID;
      Priority  : System.Interrupt_Priority;

      with function AF
        (Port : STM32.Port;
         Pin  : STM32.Pin_Index) return Alternative_Function_Code;

   package IRQ_Implementation is

      package Common is new Polling_Implementation (Periph, AF);

      protected Device with Interrupt_Priority => Priority is

         procedure Start_Reading
           (Buffer : out Unsigned_16_Array;
            Done   : A0B.Callbacks.Callback);

         function Is_Busy return Boolean;

         function Has_Error return Boolean;

      private
         procedure Interrupt_Handler;
         pragma Attach_Handler (Interrupt_Handler, Interrupt);

         Busy   : Boolean := False;
         Error  : Boolean := False;
         Buffer : System.Address;
         Last   : Unsigned_16_Index := 1;
         Next   : Positive := 1;
         Done   : A0B.Callbacks.Callback;
      end Device;

   end IRQ_Implementation;

   generic
      Periph    : in out STM32.Registers.SPI.SPI_Peripheral;
      Channel   : STM32.DMA.Channel_Id;
      Interrupt : Ada.Interrupts.Interrupt_ID;
      Priority  : System.Interrupt_Priority;

      with package RX_Stream is new STM32.DMA.Generic_DMA_Stream (<>);

      with function AF
        (Port : STM32.Port;
         Pin  : STM32.Pin_Index) return Alternative_Function_Code;

   package DMA_Implementation is

      package Common is new Polling_Implementation (Periph, AF);

      protected Device with Interrupt_Priority => Priority is

         procedure Start_Reading
           (Buffer : out Unsigned_16_Array;
            Done   : A0B.Callbacks.Callback);

         procedure Start_Continuous_Reading
           (Buffer  : out Unsigned_16_Array;
            On_Half : A0B.Callbacks.Callback;
            Enable  : Boolean);
         --  Start a circular DMA transfer into Buffer and emit On_Half each
         --  time a half of Buffer is filled. Keep I2S disabled when Enable
         --  is False, see the Enable procedure below.

         procedure Stop;
         --  Stop any active capture without emitting the callback

         procedure DMA_Complete;

         function Is_Busy return Boolean;

         function Has_Error return Boolean;

         function Completed_Halves return Interfaces.Unsigned_32;

      private
         procedure Interrupt_Handler;
         pragma Attach_Handler (Interrupt_Handler, Interrupt);

         procedure Finish;

         Busy       : Boolean := False;
         Error      : Boolean := False;
         Continuous : Boolean := False;
         Halves     : Interfaces.Unsigned_32 := 0;
         Done       : A0B.Callbacks.Callback;
      end Device;

      procedure Enable;
      --  Turn on the I2S peripheral (and its clocks) after
      --  Start_Continuous_Reading with Enable => False. This is a single
      --  register write outside of Device, so it can be called from
      --  a protected operation of any ceiling priority to start several
      --  I2S peripherals back to back.

   end DMA_Implementation;

end STM32.I2S;
