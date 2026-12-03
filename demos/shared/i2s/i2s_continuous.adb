--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  Continuous I2S capture without gaps: DMA fills Buffer in a circle and
--  signals each filled half.

with A0B.Callbacks;
with Ada.Synchronous_Task_Control;
with Interfaces;
with I2S_Board;
with STM32.I2S;
with I2S_DMA_Devices;
with Suspension_Object_Callbacks;

procedure I2S_Continuous is
   use type Interfaces.Unsigned_32;

   package Audio renames I2S_DMA_Devices.I2S_2;

   Frames_Per_Half : constant := 64;
   Half_Length     : constant := Frames_Per_Half * 4;
   --  Data_24 uses four half-words per stereo frame

   Buffer  : STM32.I2S.Unsigned_16_Array (1 .. 2 * Half_Length);
   Signal  : aliased Ada.Synchronous_Task_Control.Suspension_Object;
   On_Half : constant A0B.Callbacks.Callback :=
     Suspension_Object_Callbacks.Create_Callback (Signal);

   Processed : Interfaces.Unsigned_32 := 0;
   Lost      : Interfaces.Unsigned_32 := 0;
   Peak      : Interfaces.Unsigned_16 := 0;
begin
   Audio.Configure
     (CK        => I2S_Board.CK,
      WS        => I2S_Board.WS,
      SD        => I2S_Board.SD,
      Frequency => 16_000,
      Format    => STM32.I2S.Data_24);

   Audio.Start_Continuous_Reading (Buffer, On_Half);

   loop
      Ada.Synchronous_Task_Control.Suspend_Until_True (Signal);

      if Audio.Has_Error then
         Audio.Stop;
         raise Program_Error;
      end if;

      declare
         Completed : constant Interfaces.Unsigned_32 :=
           Audio.Completed_Halves;
         First     : constant Positive :=
           (if Completed mod 2 = 1 then Buffer'First
            else Buffer'First + Half_Length);
      begin
         --  More than one half since the last wakeup means lost data
         Lost := Lost + (Completed - Processed - 1);
         Processed := Completed;

         --  Process Buffer (First .. First + Half_Length - 1) here
         for Item of Buffer (First .. First + Half_Length - 1) loop
            Peak := Interfaces.Unsigned_16'Max (Peak, Item);
         end loop;
      end;
   end loop;
end I2S_Continuous;
