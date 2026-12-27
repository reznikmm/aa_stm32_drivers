--  SPDX-FileCopyrightText: 2025-2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with System.Storage_Elements;

package body STM32.GPIO
  with
    SPARK_Mode,
    Refined_State =>
      (Configuration => Port_Settings,
       Levels        => Port_Levels.State)
is

   --  Register layout below is the same for all STM32F4 MCUs.

   GPIO_Base : constant := 16#4002_0000#;

   type Mode_Kind is mod 4 with Size => 2;

   Mode_Input  : constant Mode_Kind := 0;
   Mode_Output : constant Mode_Kind := 1;

   type Pull_Kind is mod 4 with Size => 2;

   No_Pull        : constant Pull_Kind := 0;
   Pull_Up_Only   : constant Pull_Kind := 1;
   Pull_Down_Only : constant Pull_Kind := 2;

   type Mode_Array is array (Pin_Index) of Mode_Kind
     with Component_Size => 2, Size => 32;

   type Speed_Array is array (Pin_Index) of Output_Speed
     with Component_Size => 2, Size => 32;

   type Pull_Array is array (Pin_Index) of Pull_Kind
     with Component_Size => 2, Size => 32;

   type Boolean_Array_16 is array (Pin_Index) of Boolean
     with Component_Size => 1, Size => 16;

   type Port_Settings_Registers is record
      MODER   : Mode_Array;
      OTYPER  : Boolean_Array_16;  --  True means open drain
      OSPEEDR : Speed_Array;
      PUPDR   : Pull_Array;
   end record
     with Volatile;

   for Port_Settings_Registers use record
      MODER   at 16#00# range 0 .. 31;
      OTYPER  at 16#04# range 0 .. 15;
      OSPEEDR at 16#08# range 0 .. 31;
      PUPDR   at 16#0C# range 0 .. 31;
   end record;

   pragma Warnings (Off, "component of*padded by*");
   type Port_Settings_Array is array (Pin_Port) of Port_Settings_Registers
     with Component_Size => 16#400# * 8;
   pragma Warnings (On, "component of*padded by*");

   Port_Settings : Port_Settings_Array
     with
       Import,
       Volatile,
       Async_Readers,
       Effective_Writes,
       Address => System.Storage_Elements.To_Address (GPIO_Base);

   type Word is mod 2 ** 32;

   --  SPARK accepts only a standalone atomic object as a part of synchronized
   --  state, not an array of ports with atomic registers. So the body of this
   --  package is out of SPARK. Keep it trivial: each subprogram is a single
   --  atomic access to a register.

   package Port_Levels
     with
       Abstract_State =>
         (State with
            Synchronous,
            External => (Async_Readers, Async_Writers, Effective_Writes)),
       Initializes => State
   is
      procedure Write_BSRR (Port : Pin_Port; Value : Word)
        with Global => (In_Out => State), Always_Terminates, Inline;

      function Read_IDR (Port : Pin_Port) return Word
        with Volatile_Function, Global => (Input => State), Inline;
   end Port_Levels;

   function To_Pull (Pull_Up, Pull_Down : Boolean) return Pull_Kind is
     (if Pull_Up then Pull_Up_Only
      elsif Pull_Down then Pull_Down_Only
      else No_Pull);

   ---------------------
   -- Configure_Input --
   ---------------------

   procedure Configure_Input
     (Pin       : STM32.Pin;
      Pull_Up   : Boolean := False;
      Pull_Down : Boolean := False)
   is
      Port  : constant Pin_Port := STM32.Port (Pin);
      Index : constant Pin_Index := STM32.Index (Pin);
   begin
      STM32.RCC.Enable_GPIO (Port);
      Port_Settings (Port).PUPDR (Index) := To_Pull (Pull_Up, Pull_Down);
      Port_Settings (Port).MODER (Index) := Mode_Input;
   end Configure_Input;

   ----------------------
   -- Configure_Output --
   ----------------------

   procedure Configure_Output
     (Pin        : STM32.Pin;
      Pull_Up    : Boolean := False;
      Pull_Down  : Boolean := False;
      Open_Drain : Boolean := False;
      Speed      : Output_Speed := Low_Speed)
   is
      Port  : constant Pin_Port := STM32.Port (Pin);
      Index : constant Pin_Index := STM32.Index (Pin);
   begin
      STM32.RCC.Enable_GPIO (Port);
      Port_Settings (Port).OTYPER (Index) := Open_Drain;
      Port_Settings (Port).OSPEEDR (Index) := Speed;
      Port_Settings (Port).PUPDR (Index) := To_Pull (Pull_Up, Pull_Down);
      --  Drive the pin only when everything else is ready
      Port_Settings (Port).MODER (Index) := Mode_Output;
   end Configure_Output;

   ---------------
   -- Get_Input --
   ---------------

   function Get_Input (Pin : STM32.Pin) return STM32.Bit is
      Value : constant Word := Port_Levels.Read_IDR (STM32.Port (Pin));
   begin
      return (if (Value and 2 ** STM32.Index (Pin)) = 0 then 0 else 1);
   end Get_Input;

   -----------------
   -- Port_Levels --
   -----------------

   package body Port_Levels
     with SPARK_Mode => Off
   is

      type Atomic_Word is new Word with Atomic;

      type Port_Levels_Registers is record
         IDR  : Atomic_Word;
         BSRR : Atomic_Word;
      end record
        with Volatile;

      for Port_Levels_Registers use record
         IDR  at 16#10# range 0 .. 31;
         BSRR at 16#18# range 0 .. 31;
      end record;

      pragma Warnings (Off, "component of*padded by*");
      type Port_Levels_Array is array (Pin_Port) of Port_Levels_Registers
        with Component_Size => 16#400# * 8;
      pragma Warnings (On, "component of*padded by*");

      Registers : Port_Levels_Array
        with
          Import,
          Volatile,
          Address => System.Storage_Elements.To_Address (GPIO_Base);

      --------------
      -- Read_IDR --
      --------------

      function Read_IDR (Port : Pin_Port) return Word is
        (Word (Registers (Port).IDR));

      ----------------
      -- Write_BSRR --
      ----------------

      procedure Write_BSRR (Port : Pin_Port; Value : Word) is
      begin
         Registers (Port).BSRR := Atomic_Word (Value);
      end Write_BSRR;

   end Port_Levels;

   ----------------
   -- Set_Output --
   ----------------

   procedure Set_Output
     (Pin   : STM32.Pin;
      Value : STM32.Bit)
   is
      Index : constant Pin_Index := STM32.Index (Pin);
   begin
      --  Lower half of BSRR sets pins, upper half resets them
      Port_Levels.Write_BSRR
        (STM32.Port (Pin),
         (if Value = 1 then 2 ** Index else 2 ** (Index + 16)));
   end Set_Output;

end STM32.GPIO;
