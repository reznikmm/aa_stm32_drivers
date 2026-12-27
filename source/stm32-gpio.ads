--  SPDX-FileCopyrightText: 2025-2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  GPIO pins, polling API.
--
--  Set_Output and Get_Input access the hardware with a single atomic write or
--  read, so they can be called from any task. Configure_* procedures use
--  read-modify-write sequences, so they should be called from one task only.
--  The package state is split accordingly to let GNATprove check this.

with STM32.RCC;

package STM32.GPIO
  with
    SPARK_Mode,
    Abstract_State =>
      ((Configuration with
          External => (Async_Readers, Effective_Writes)),
       (Levels with
          Synchronous,
          External => (Async_Readers, Async_Writers, Effective_Writes))),
    Initializes => (Configuration, Levels)
is
   pragma Preelaborate;

   type Output_Speed is
     (Low_Speed, Medium_Speed, High_Speed, Very_High_Speed)
       with Size => 2;
   --  Output slew rate (OSPEEDR register). See the I/O AC characteristics in
   --  the datasheet for the maximum frequency at given load and voltage.

   procedure Configure_Output
     (Pin        : STM32.Pin;
      Pull_Up    : Boolean := False;
      Pull_Down  : Boolean := False;
      Open_Drain : Boolean := False;
      Speed      : Output_Speed := Low_Speed)
     with
       Global => (In_Out => (Configuration, STM32.RCC.Clock_Enable)),
       Pre    => not (Pull_Up and Pull_Down),
       Always_Terminates;
   --  Switch pin to output. Default Speed is the lowest one, to reduce noise
   --  and power consumption. Raise it for fast signals.

   procedure Configure_Input
     (Pin       : STM32.Pin;
      Pull_Up   : Boolean := False;
      Pull_Down : Boolean := False)
     with
       Global => (In_Out => (Configuration, STM32.RCC.Clock_Enable)),
       Pre    => not (Pull_Up and Pull_Down),
       Always_Terminates;
   --  Switch pin to input

   procedure Set_Output
     (Pin   : STM32.Pin;
      Value : STM32.Bit)
     with
       Global => (In_Out => Levels),
       Always_Terminates;
   --  Set output level of the pin. The pin should be configured first,
   --  because the port ignores writes until its clock is enabled.

   function Get_Input (Pin : STM32.Pin) return STM32.Bit
     with
       Volatile_Function,
       Global => (Input => Levels);
   --  Read current level of the pin (for an output pin too)

end STM32.GPIO;
