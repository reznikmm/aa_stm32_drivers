--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with STM32.Registers.RCC;

package body STM32.I2S.PLL is

   RCC : STM32.Registers.RCC.RCC_Peripheral renames
     STM32.Registers.RCC.RCC_Periph;

   -----------
   -- Apply --
   -----------

   procedure Apply (Value : Settings) is
   begin
      RCC.CR.PLLI2SON := False;
      RCC.CFGR.I2SSRC := False;  --  PLLI2S

      RCC.PLLI2SCFGR.PLLI2SM := Interfaces.Unsigned_32 (Value.M);
      RCC.PLLI2SCFGR.PLLI2SN := Interfaces.Unsigned_32 (Value.N);
      RCC.PLLI2SCFGR.PLLI2SR := Interfaces.Unsigned_32 (Value.R);

      RCC.CR.PLLI2SON := True;

      while not RCC.CR.PLLI2SRDY loop
         null;
      end loop;
   end Apply;

   -------------
   -- Current --
   -------------

   function Current return Settings is
      Value : constant STM32.Registers.RCC.PLLI2SCFGR_Register :=
        RCC.PLLI2SCFGR;
   begin
      return (M => Natural (Value.PLLI2SM),
              N => Natural (Value.PLLI2SN),
              R => Natural (Value.PLLI2SR));
   end Current;

   ---------------------------
   -- Has_Own_Input_Divider --
   ---------------------------

   function Has_Own_Input_Divider return Boolean is (True);

   ----------------
   -- Is_Running --
   ----------------

   function Is_Running return Boolean is
     (RCC.CR.PLLI2SON and then not RCC.CFGR.I2SSRC);

end STM32.I2S.PLL;
