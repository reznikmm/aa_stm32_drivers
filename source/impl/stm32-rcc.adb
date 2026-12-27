--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with System.Storage_Elements;

package body STM32.RCC
  with
    SPARK_Mode,
    Refined_State => (Clock_Enable => AHB1ENR)
is

   AHB1ENR_Address : constant := 16#4002_3830#;
   --  The same for all STM32F4 MCUs

   type GPIO_Enable_Array is array (Pin_Port) of Boolean
     with Component_Size => 1, Size => 11;

   type Reserved_Array is array (11 .. 31) of Boolean
     with Component_Size => 1, Size => 21;

   type AHB1ENR_Register is record
      GPIOxEN : GPIO_Enable_Array;
      Other   : Reserved_Array;  --  CRC, DMA, etc
   end record
     with Volatile, Size => 32;

   for AHB1ENR_Register use record
      GPIOxEN at 0 range 0 .. 10;
      Other   at 0 range 11 .. 31;
   end record;

   AHB1ENR : AHB1ENR_Register
     with
       Import,
       Volatile,
       Async_Readers,
       Effective_Writes,
       Address => System.Storage_Elements.To_Address (AHB1ENR_Address);

   -----------------
   -- Enable_GPIO --
   -----------------

   procedure Enable_GPIO (Port : Pin_Port) is
      Dummy : Boolean;
   begin
      AHB1ENR.GPIOxEN (Port) := True;
      --  A peripheral is accessible 2 AHB cycles after enabling its clock (see
      --  STM32F4 errata sheets). Reading the register back provides the delay.
      Dummy := AHB1ENR.GPIOxEN (Port);
   end Enable_GPIO;

end STM32.RCC;
