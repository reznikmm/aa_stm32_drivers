--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

pragma Ada_2022;

package STM32.Alternative_Functions is

   function I2S_1
     (Dummy  : STM32.Port;
      Ignore : STM32.Pin_Index) return Alternative_Function_Code is (5)
        with Static;

   function I2S_2
     (Dummy  : STM32.Port;
      Ignore : STM32.Pin_Index) return Alternative_Function_Code is (5)
        with Static;

   function I2S_3
     (Port : STM32.Port;
      Pin  : STM32.Pin_Index) return Alternative_Function_Code is
        (case Port is
         when PB => (if Pin = 12 then 7 else 6),
         when PC => 6,
         when PD => 5,
         when others => 15)
           with Static;

   function I2S_4
     (Port   : STM32.Port;
      Ignore : STM32.Pin_Index) return Alternative_Function_Code is
        (case Port is
         when PA | PE => 5,
         when PB => 6,
         when others => 15)
           with Static;

   function I2S_5
     (Dummy  : STM32.Port;
      Ignore : STM32.Pin_Index) return Alternative_Function_Code is (6)
        with Static;

end STM32.Alternative_Functions;
