--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  GPIO polling demo: LED_1 blinks, LED_2 is on while the button is pressed.
--  Pins are defined in the Board package of each demo crate.

with Ada.Real_Time;

with STM32.GPIO;

with Board;

procedure GPIO_Polling
  with SPARK_Mode
is
   use type Ada.Real_Time.Time;
   use type STM32.Bit;

   Period : constant Ada.Real_Time.Time_Span :=
     Ada.Real_Time.Milliseconds (10);
   --  Button polling period

   Half_Blink : constant := 50;
   --  LED_1 toggles each Half_Blink periods

   Now     : Ada.Real_Time.Time;
   Pressed : STM32.Bit;
   LED     : STM32.Bit := Board.LED_On;
begin
   STM32.GPIO.Configure_Output (Board.LED_1);
   STM32.GPIO.Configure_Output (Board.LED_2);

   STM32.GPIO.Configure_Input
     (Board.Button,
      Pull_Up   => Board.Button_Pressed = 0,
      Pull_Down => Board.Button_Pressed = 1);

   loop
      STM32.GPIO.Set_Output (Board.LED_1, LED);
      LED := not LED;

      for J in 1 .. Half_Blink loop
         Pressed := STM32.GPIO.Get_Input (Board.Button);

         STM32.GPIO.Set_Output
           (Board.LED_2,
            (if Pressed = Board.Button_Pressed
             then Board.LED_On
             else not Board.LED_On));

         Now := Ada.Real_Time.Clock;
         delay until Now + Period;
      end loop;
   end loop;
end GPIO_Polling;
