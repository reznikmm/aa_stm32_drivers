--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  Access to the PLLI2S registers. Their layout differs between MCUs, so the
--  body is provided for each MCU.

private package STM32.I2S.PLL is

   type Settings is record
      M : Natural;  --  Input divider (2 .. 63)
      N : Natural;  --  VCO multiplier (50 .. 432)
      R : Natural;  --  I2S clock divider (2 .. 7)
   end record;

   function Has_Own_Input_Divider return Boolean;
   --  True if PLLI2S has its own M divider (PLLI2SM). Otherwise it shares
   --  the divider of the main PLL (PLLCFGR.PLLM).

   function Is_Running return Boolean;
   --  PLLI2S is enabled and selected as the I2S clock source

   function Current return Settings;
   --  Current PLLI2S settings, M is always the effective divider

   procedure Apply (Value : Settings);
   --  Stop PLLI2S, program it (M is ignored if there is no own divider),
   --  select it as I2S clock source, start it and wait until it is ready.

end STM32.I2S.PLL;
