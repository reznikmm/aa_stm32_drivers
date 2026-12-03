--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

with A0B.Callbacks.Generic_Parameterless;
with STM32.GPIO;
with STM32.I2S.PLL;
with STM32.Registers.GPIO;
with STM32.Registers.RCC;
with STM32.System_Clocks;

package body STM32.I2S is

   use type Interfaces.Unsigned_64;
   use type PLL.Settings;

   ---------------------
   -- Configure_Clock --
   ---------------------

   procedure Configure_Clock
     (Frequency  : Positive;
      Frame_Bits : Positive;
      Divider    : out Natural;
      Actual     : out Natural)
   is
      HSI_Frequency : constant := 16_000_000;

      VCO_Input_Min : constant := 1_000_000;
      VCO_Input_Max : constant := 2_000_000;
      VCO_Min       : constant := 100_000_000;
      VCO_Max       : constant := 432_000_000;
      I2S_Clock_Max : constant := 192_000_000;

      subtype U64 is Interfaces.Unsigned_64;

      Rate : constant U64 := U64 (Frame_Bits) * U64 (Frequency);

      Main : constant STM32.Registers.RCC.PLLCFGR_Register :=
        STM32.Registers.RCC.RCC_Periph.PLLCFGR;

      Source : constant U64 :=
        (if Main.PLLSRC then U64 (STM32.System_Clocks.HSE)
         else HSI_Frequency);

      First_M : constant Natural :=
        (if PLL.Has_Own_Input_Divider then 2 else Natural (Main.PLLM));
      Last_M  : constant Natural :=
        (if PLL.Has_Own_Input_Divider then 63 else Natural (Main.PLLM));

      Best       : PLL.Settings := (2, 50, 2);
      Best_Div   : U64 := 0;
      Best_Rate  : U64 := 0;  --  Hz
      Best_Error : U64 := U64'Last;  --  parts per billion
      Found      : Boolean := False;
   begin
      Divider := 0;
      Actual := 0;

      --  M < 2 means the PLL input divider is not set up
      Search : for M in First_M .. Last_M loop
         if M >= 2
           and then Source >= U64 (M) * VCO_Input_Min
           and then Source <= U64 (M) * VCO_Input_Max
         then
            for N in 50 .. 432 loop
               --  VCO = Source * N / M
               if Source * U64 (N) >= U64 (M) * VCO_Min
                 and then Source * U64 (N) <= U64 (M) * VCO_Max
               then
                  for R in 2 .. 7 loop
                     --  Clock = Source * N / (M * R). Compare it with
                     --  Rate * Div, both multiplied by M * R.
                     declare
                        Num : constant U64 := Source * U64 (N);
                        Den : constant U64 := U64 (M * R) * Rate;
                        Div : constant U64 := (2 * Num + Den) / (2 * Den);
                     begin
                        if Num <= U64 (M * R) * I2S_Clock_Max
                          and then Div in 4 .. 511
                        then
                           declare
                              Diff  : constant U64 :=
                                (if Num > Div * Den then Num - Div * Den
                                 else Div * Den - Num);
                              Error : constant U64 :=
                                Diff * 1_000_000_000 / (Div * Den);
                              Quot  : constant U64 :=
                                U64 (M * R) * U64 (Frame_Bits) * Div;
                           begin
                              if not Found or else Error < Best_Error then
                                 Found := True;
                                 Best := (M, N, R);
                                 Best_Div := Div;
                                 Best_Rate := (2 * Num + Quot) / (2 * Quot);
                                 Best_Error := Error;

                                 exit Search when Diff = 0;
                              end if;
                           end;
                        end if;
                     end;
                  end loop;
               end if;
            end loop;
         end if;
      end loop Search;

      if not Found then
         return;
      end if;

      --  Another I2S peripheral may be using PLLI2S already. Don't touch it
      --  (and don't glitch its clock) if the settings are the same.

      if not PLL.Is_Running or else PLL.Current /= Best then
         PLL.Apply (Best);
      end if;

      Divider := Natural (Best_Div);
      Actual := Natural (Best_Rate);
   end Configure_Clock;

   --------------------
   -- Clear_Receiver --
   --------------------

   procedure Clear_Receiver
     (Periph : in out STM32.Registers.SPI.SPI_Peripheral)
   is
      Data  : constant STM32.Registers.SPI.DR_Register := Periph.DR;
      State : constant STM32.Registers.SPI.SR_Register := Periph.SR;
      pragma Unreferenced (Data, State);
   begin
      --  Reading DR followed by SR clears RXNE and OVR.
      null;
   end Clear_Receiver;

   ----------------------------
   -- Polling_Implementation --
   ----------------------------

   package body Polling_Implementation is

      procedure Init_GPIO (Item : Pin; Pull_Down : Boolean);

      ---------------
      -- Configure --
      ---------------

      procedure Configure
        (CK        : Pin;
         WS        : Pin;
         SD        : Pin;
         Frequency : Positive;
         Actual    : out Natural;
         Format    : Data_Format;
         Standard  : I2S_Standard;
         Polarity  : Clock_Polarity)
      is
         Frame_Bits : constant Positive :=
           (if Format = Data_16 then 32 else 64);
         Divider    : Natural;
         Config     : STM32.Registers.SPI.I2SCFGR_Register;
      begin
         --  Select PLLI2S settings and I2SDIV before touching the
         --  peripheral. Divider = 0 if the rate is unreachable.
         Configure_Clock (Frequency, Frame_Bits, Divider, Actual);

         if Divider = 0 then
            return;
         end if;

         Periph.I2SCFGR.I2SE := False;
         Periph.CR1.SPE := False;
         Periph.CR2 :=
           (RXDMAEN => False,
            TXDMAEN => False,
            SSOE    => False,
            FRF     => False,
            ERRIE   => False,
            RXNEIE  => False,
            TXEIE   => False,
            others  => 0);
         Clear_Receiver (Periph);

         Init_GPIO (CK, Pull_Down => False);
         Init_GPIO (WS, Pull_Down => False);
         Init_GPIO (SD, Pull_Down => True);

         Periph.I2SPR :=
           (I2SDIV => Interfaces.Unsigned_32 (Divider / 2),
            ODD    => Divider mod 2 = 1,
            MCKOE  => False,
            others => 0);

         --  Preserve reserved bits: their Ada types differ between targets.
         Config := Periph.I2SCFGR;
         Config.CHLEN := Format /= Data_16;
         Config.DATLEN :=
           (case Format is
               when Data_16 => 0,
               when Data_24 => 1,
               when Data_32 => 2);
         Config.CKPOL := Polarity = Idle_High;
         Config.I2SSTD := I2S_Standard'Pos (Standard);
         Config.PCMSYNC := False;
         Config.I2SCFG := 3;  --  Master receive
         Config.I2SE := False;
         Config.I2SMOD := True;
         Periph.I2SCFGR := Config;

         Error := False;
      end Configure;

      ---------------
      -- Has_Error --
      ---------------

      function Has_Error return Boolean is (Error);

      ---------------
      -- Init_GPIO --
      ---------------

      procedure Init_GPIO (Item : Pin; Pull_Down : Boolean) is
         GPIO : STM32.Registers.GPIO.GPIO_Peripheral renames
           STM32.Registers.GPIO.GPIO_Periph (Item.Port);
      begin
         STM32.GPIO.Enable_GPIO (Item.Port);
         GPIO.MODER (Item.Pin) := STM32.Registers.GPIO.Mode_AF;
         GPIO.OSPEEDR (Item.Pin) := STM32.Registers.GPIO.Speed_100MHz;
         GPIO.OTYPER (Item.Pin) := STM32.Registers.GPIO.Push_Pull;
         GPIO.PUPDR (Item.Pin) :=
           (if Pull_Down then STM32.Registers.GPIO.Pull_Down
              else STM32.Registers.GPIO.No_Pull);

         GPIO.AFR (Item.Pin) :=
           Interfaces.Unsigned_32 (AF (Item.Port, Item.Pin));
      end Init_GPIO;

      -------------
      -- Receive --
      -------------

      procedure Receive (Buffer : out Unsigned_16_Array) is
         State : STM32.Registers.SPI.SR_Register;
      begin
         Error := False;
         Clear_Receiver (Periph);
         Periph.I2SCFGR.I2SE := True;

         for Item of Buffer loop
            loop
               State := Periph.SR;
               exit when State.RXNE or State.OVR;
            end loop;

            if State.OVR then
               Error := True;
               exit;
            end if;

            Item := Interfaces.Unsigned_16 (Periph.DR.DR);
         end loop;

         Periph.I2SCFGR.I2SE := False;
         Clear_Receiver (Periph);
      end Receive;

   end Polling_Implementation;

   ------------------------
   -- IRQ_Implementation --
   ------------------------

   package body IRQ_Implementation is

      protected body Device is

         function Is_Busy return Boolean is (Busy);
         function Has_Error return Boolean is (Error);

         -----------------------
         -- Interrupt_Handler --
         -----------------------

         procedure Interrupt_Handler is
            Data : Unsigned_16_Array (1 .. Last)
              with Import, Address => Buffer;
            State : constant STM32.Registers.SPI.SR_Register := Periph.SR;
         begin
            if not Busy then
               return;
            end if;

            if State.OVR then
               Error := True;
            elsif State.RXNE then
               Data (Next) := Interfaces.Unsigned_16 (Periph.DR.DR);
               Next := Next + 1;
            end if;

            if Error or else Next > Last then
               Periph.CR2.RXNEIE := False;
               Periph.CR2.ERRIE := False;
               Periph.I2SCFGR.I2SE := False;
               Clear_Receiver (Periph);
               Busy := False;
               A0B.Callbacks.Emit_Once (Done);
            end if;
         end Interrupt_Handler;

         -------------------
         -- Start_Reading --
         -------------------

         procedure Start_Reading
           (Buffer : out Unsigned_16_Array;
            Done   : A0B.Callbacks.Callback) is
         begin
            if Busy then
               raise Program_Error;
            end if;

            Device.Buffer := Buffer'Address;
            Last := Buffer'Length;
            Next := 1;
            Device.Done := Done;
            Error := False;
            Busy := True;

            Clear_Receiver (Periph);
            Periph.CR2.RXNEIE := True;
            Periph.CR2.ERRIE := True;
            Periph.I2SCFGR.I2SE := True;
         end Start_Reading;

      end Device;

   end IRQ_Implementation;

   ------------------------
   -- DMA_Implementation --
   ------------------------

   package body DMA_Implementation is

      use type Interfaces.Unsigned_32;

      procedure On_DMA_Complete;

      package DMA_Callback is new A0B.Callbacks.Generic_Parameterless
        (On_DMA_Complete);

      protected body Device is

         function Is_Busy return Boolean is (Busy);
         function Has_Error return Boolean is (Error);
         function Completed_Halves return Interfaces.Unsigned_32 is (Halves);

         ------------------
         -- DMA_Complete --
         ------------------

         procedure DMA_Complete is
         begin
            if Busy and Continuous then
               Halves := Halves + 1;

               if Periph.SR.OVR then
                  Error := True;
                  Finish;
               else
                  A0B.Callbacks.Emit (Done);
               end if;
            elsif Busy then
               Error := Periph.SR.OVR;
               Finish;
            end if;
         end DMA_Complete;

         ------------
         -- Finish --
         ------------

         procedure Finish is
         begin
            Periph.CR2.RXDMAEN := False;
            Periph.CR2.ERRIE := False;
            Periph.I2SCFGR.I2SE := False;
            Clear_Receiver (Periph);
            Busy := False;

            if Continuous then
               Continuous := False;
               A0B.Callbacks.Emit (Done);
               A0B.Callbacks.Unset (Done);
            else
               A0B.Callbacks.Emit_Once (Done);
            end if;
         end Finish;

         -----------------------
         -- Interrupt_Handler --
         -----------------------

         procedure Interrupt_Handler is
            Remaining : Interfaces.Unsigned_16;
         begin
            if Busy and then Periph.SR.OVR then
               Error := True;
               Periph.CR2.RXDMAEN := False;
               Periph.I2SCFGR.I2SE := False;
               RX_Stream.Stop_Transfer (Remaining);
               Finish;
            end if;
         end Interrupt_Handler;

         ------------------------------
         -- Start_Continuous_Reading --
         ------------------------------

         procedure Start_Continuous_Reading
           (Buffer  : out Unsigned_16_Array;
            On_Half : A0B.Callbacks.Callback;
            Enable  : Boolean) is
         begin
            if Busy then
               raise Program_Error;
            end if;

            Device.Done := On_Half;
            Error := False;
            Busy := True;
            Continuous := True;
            Halves := 0;
            Clear_Receiver (Periph);

            RX_Stream.Start_Circular_Transfer
              (Channel => Channel,
               Source  =>
                 (Address     => Periph.DR'Address,
                  Item_Length => 2,
                  Increment   => 0,
                  Burst       => 1),
               Target  =>
                 (Address     => Buffer'Address,
                  Item_Length => 2,
                  Increment   => 2,
                  Burst       => 1),
               Count   => Buffer'Length,
               FIFO    => 0,
               Prio    => STM32.DMA.High,
               On_Half => DMA_Callback.Create_Callback);

            Periph.CR2.RXDMAEN := True;
            Periph.CR2.ERRIE := True;

            if Enable then
               Periph.I2SCFGR.I2SE := True;
            end if;
         end Start_Continuous_Reading;

         -------------------
         -- Start_Reading --
         -------------------

         procedure Start_Reading
           (Buffer : out Unsigned_16_Array;
            Done   : A0B.Callbacks.Callback) is
         begin
            if Busy then
               raise Program_Error;
            end if;

            Device.Done := Done;
            Error := False;
            Busy := True;
            Continuous := False;
            Clear_Receiver (Periph);

            RX_Stream.Start_Transfer
              (Channel => Channel,
               Source  =>
                 (Address     => Periph.DR'Address,
                  Item_Length => 2,
                  Increment   => 0,
                  Burst       => 1),
               Target  =>
                 (Address     => Buffer'Address,
                  Item_Length => 2,
                  Increment   => 2,
                  Burst       => 1),
               Count   => Buffer'Length,
               FIFO    => 0,
               Prio    => STM32.DMA.High,
               Done    => DMA_Callback.Create_Callback);

            Periph.CR2.RXDMAEN := True;
            Periph.CR2.ERRIE := True;
            Periph.I2SCFGR.I2SE := True;
         end Start_Reading;

         ----------
         -- Stop --
         ----------

         procedure Stop is
            Remaining : Interfaces.Unsigned_16;
         begin
            if Busy then
               Periph.CR2.RXDMAEN := False;
               Periph.CR2.ERRIE := False;
               Periph.I2SCFGR.I2SE := False;
               RX_Stream.Stop_Transfer (Remaining);
               Clear_Receiver (Periph);
               Busy := False;
               Continuous := False;
               A0B.Callbacks.Unset (Done);
            end if;
         end Stop;

      end Device;

      ------------
      -- Enable --
      ------------

      procedure Enable is
      begin
         Periph.I2SCFGR.I2SE := True;
      end Enable;

      ---------------------
      -- On_DMA_Complete --
      ---------------------

      procedure On_DMA_Complete is
      begin
         --  Runs inside the stream protected object. Do not call any stream
         --  operation here, including Has_Error; callers query it afterwards.
         Device.DMA_Complete;
      end On_DMA_Complete;

   end DMA_Implementation;

end STM32.I2S;
