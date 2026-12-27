--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  Reset and clock control: enabling peripheral clocks.
--
--  This package is the only owner of the clock enable registers. It updates
--  them with read-modify-write sequences, so call it from one task only.
--  GNATprove reports a data race otherwise.

package STM32.RCC
  with
    SPARK_Mode,
    Abstract_State =>
      (Clock_Enable with External => (Async_Readers, Effective_Writes)),
    Initializes => Clock_Enable
is
   pragma Preelaborate;

   procedure Enable_GPIO (Port : Pin_Port)
     with
       Global => (In_Out => Clock_Enable),
       Always_Terminates;
   --  Enable clock of the GPIO port. The port is ready to use on return.

end STM32.RCC;
