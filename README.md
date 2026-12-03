# aa_stm32_drivers

> Another Ada STM32 MCU Drivers Library

A lightweight, generic-based driver library for STM32 microcontrollers.
This library provides low-level drivers for common peripherals while
prioritizing simplicity and efficiency.

## Driver Support Matrix

| Driver| Polling | IRQ | DMA |
| ----- | ------- | --- | --- |
| GPIO  |   Y     |  Y  |     |
| UART  |   Y     |  Y  |  Y  |
| I2C   |   -     |  Y  |  Y  |
| SPI   |   Y     |  Y  |  Y  |
| I2S RX|   Y     |  Y  |  Y  |
| TIM   |   basic |  Y  |  Y  |
| RNG   |   Y     |  Y  |     |
| Flash |   -     |  Y  |     |
| UID   |   Y     |     |     |
| SDIO  |   Y     |  Y  |  Y  |
| FSMC  |         |     |     |
| SDRAM |         |     |     |

## Table of Contents

- [Driver Support Matrix](#driver-support-matrix)
- [Features](#features)
- [Design Philosophy](#design-philosophy)
- [Installation](#installation)
- [Usage](#usage)
  - [GPIO](#gpio)
  - [UART/USART](#uartusart)
    - [UART Polling](#uart-polling)
    - [UART Interrupts](#uart-interrupts)
    - [UART DMA](#uart-dma)
  - [I2C](#i2c)
    - [I2C Interrupts](#i2c-interrupts)
    - [I2C DMA](#i2c-dma)
  - [SPI](#spi)
    - [SPI Polling](#spi-polling)
    - [SPI Interrupts and DMA](#spi-interrupts-and-dma)
  - [I2S master reception](#i2s-master-reception)
    - [Continuous I2S capture](#continuous-i2s-capture)
  - [Timers](#timers)
    - [Basic timer with no compare/capture channel (no GPIO pin)](#basic-timer-with-no-comparecapture-channel-no-gpio-pin)
    - [Generic timer with a single compare/capture channel (1 GPIO pin)](#generic-timer-with-a-single-comparecapture-channel-1-gpio-pin)
    - [Generic timer with 2 compare/capture channels](#generic-timer-with-2-comparecapture-channels)
    - [Generic timer with 4 compare/capture channels](#generic-timer-with-4-comparecapture-channels)
    - [Basic timer with interrupt](#basic-timer-with-interrupt)
    - [PWM with timers](#pwm-with-timers)
  - [Timers with DMA](#timers-with-dma)
  - [UID](#uid)
  - [Flash](#flash)
  - [FSMC (Flexible static memory controller)](#flexible-static-memory-controller-fsmc)
  - [SDRAM (Flexible memory controller, FMC)](#sdram-flexible-memory-controller-fmc)
  - [RNG (Random Number Generator)](#rng)
  - [SDIO](#sdio)
  - [DMA streams](#dma-streams)
- [Demos](#demos)
- [Maintainer](#maintainer)
- [Contribute](#contribute)
- [License](#license)

## Features

- Simple and efficient peripheral drivers for:
  - GPIO (Polling, Interrupts APIs)
  - UART (Polling, Interrupts, DMA APIs)
  - I2C (Interrupts, DMA APIs)
  - SPI (Polling, Interrupts, DMA APIs)
  - I2S master reception (Polling, Interrupts, DMA APIs)
  - Timers (Interrupts, DMA APIs)
  - MCUs UID
  - SDIO host controller for `stm32f4` and `stm32f429` (Polling, Interrupts, DMA APIs)
  - Flash for `stm32f429` (Interrupts API)
  - Flexible static memory controller (FSMC) for `stm32f40x`
  - SDRAM controller (FMC SDRAM) for `stm32f429disco`
- Support for:
  - STM32F407 (using the `light-tasking-stm32f4` Ada runtime library)
  - STM32F429 (using the `light-tasking-stm32f429disco` Ada runtime library)

## Design Philosophy

This library avoids using tagged types (object-oriented programming, as used
in the Ada Drivers Library and HAL) in favor of Ada generics.
The rationale for this decision includes:

- Most embedded applications use a fixed hardware configuration and don't
  require runtime polymorphism to switch between different peripheral
  implementations.
- Generic units provide compile-time specialization, leading to more
  efficient code.
- A simpler implementation without the overhead of tagged types.
- Better optimization opportunities for the compiler.

## Installation

Add this library to your project using Alire:

```shell
alr with aa_stm32_drivers --use=https://github.com/reznikmm/aa_stm32_drivers
```

## Usage

STM32 devices use pins grouped into ports. To specify a pin, provide a port
name (enumeration literals `PA`, `PB`, etc) and a pin number (0 to 15).

### GPIO

To configure a GPIO pin for output, use the `Configure_Output` procedure:

```ada
STM32.GPIO.Configure_Output (Pin => (STM32.PA, 1));
```

Set the pin state using:

```ada
STM32.GPIO.Set_Output (Pin => (STM32.PA, 1), Value => 0);  -- Clear pin
STM32.GPIO.Set_Output (Pin => (STM32.PA, 1), Value => 1);  -- Set pin
```

For input pins, configure them as interrupt sources and optionally
enable pull-up or pull-down resistors:

```ada
STM32.GPIO.Configure_Interrupt (Pin => (STM32.PA, 1));  -- No pull-up/down resistors
STM32.GPIO.Configure_Interrupt (Pin => (STM32.PA, 1), Pull_Up => True);
STM32.GPIO.Configure_Interrupt (Pin => (STM32.PA, 1), Pull_Down => True);
```

Don't forget to clear the interrupt flag when handling an interrupt:

```ada
STM32.GPIO.Clear_Interrupt (Pin => (STM32.PA, 1));
```

### UART/USART

#### UART Polling

The polling API is the simplest way to use UART/USART. It is ideal for debug
output (UART print), bootloaders, or simple programs where you do not want to
deal with callbacks. It is indispensable when you need to send a small number
of bytes.

There are no device objects or package instantiations. Use the appropriate
package, for example `STM32.UART.Polling_UART_5`, and call the procedures
directly. Use `Configure` to set up the peripheral, `Send` to transmit a
single byte, and `Put` to send a string (sequence of bytes).

Example:

```ada
with STM32.UART.Polling_UART_5;

procedure Main is
begin
  STM32.UART.Polling_UART_5.Configure
    (TX   => (STM32.PC, 12),
    RX   => (STM32.PD, 2),
    Rate => 115_200);

  STM32.UART.Polling_UART_5.Put ("Hello, world!\r\n");
end Main;
```

#### UART Interrupts

This variant supports USART 1, 2, 3, 6 and UART 4, 5. To use UART/USART with
interrupts, `with` the corresponding package, declare a device object, and
configure it with TX/RX pins and baud rate. Specify an interrupt priority for
the protected object.

```ada
with STM32.UART.USART_1;

procedure Main is
   package USART_1 is new STM32.UART.USART_1 (Priority => 241);
begin
   USART_1.Configure
     (TX    => (STM32.PA, 9),
      RX    => (STM32.PA, 10),
      Speed => 115_200);
end Main;
```

Use `Start_Reading` to initiate reading and `Start_Writing` for writing.
The library leverages the
[`A0B.Callbacks` crate](https://github.com/godunko/a0b-callbacks)
for callbacks.

```ada
with Ada.Synchronous_Task_Control;
with A0B.Callbacks.Generic_Subprogram;
with STM32.UART.USART_1;

procedure Main is
   package Suspension_Object_Callbacks is new
     A0B.Callbacks.Generic_Subprogram
       (Ada.Synchronous_Task_Control.Suspension_Object,
        Ada.Synchronous_Task_Control.Set_True);

   package USART_1 is new STM32.UART.USART_1 (Priority => 241);

   Buffer  : String (1 .. 8);
   Signal  : aliased Ada.Synchronous_Task_Control.Suspension_Object;
   Done    : constant A0B.Callbacks.Callback :=
     Suspension_Object_Callbacks.Create_Callback (Signal);
begin
   USART_1.Configure
     (TX    => (STM32.PA, 9),
      RX    => (STM32.PA, 10),
      Speed => 115_200);

   loop
      USART_1.Start_Reading
        (Buffer'Address, Buffer'Length, Done);

      Ada.Synchronous_Task_Control.Suspend_Until_True (Signal);

      -- Process Buffer here
   end loop;
end Main;
```

#### UART DMA

The DMA variant of UART/USART allows efficient transfer of large amounts of
data with minimal CPU load. The API is analogous to the Interrupts variant.

### I2C

The I2C driver provides two variants with the same high-level API:

- Interrupt-driven: `STM32.I2C.I2C_1`
- DMA-assisted: `STM32.I2C.DMA_I2C_1`

#### I2C Interrupts

Configure an I2C device by providing SDA, SCL pins, and the speed:

The driver is interrupt-driven. The interrupt handler must respond before the
I2C hardware shifts out the next byte — in particular, it must assert NACK in
time at the end of a read transaction. If a higher-priority interrupt preempts
the I2C handler and causes it to miss that window, the transfer will
malfunction. It is therefore **strongly recommended to assign the highest
available interrupt priority** to the I2C device:

```ada
with STM32.I2C.I2C_1;

procedure Main is
   package I2C_1 is new STM32.I2C.I2C_1 (Priority => 255);
   --  Use the highest interrupt priority to ensure timely NACK handling.
begin
   I2C_1.Configure
     (SDA => (STM32.PB, 7),
      SCL => (STM32.PB, 8),
      Speed => 400_000);
end Main;
```

Use `Start_Data_Exchange` to initiate transfers. The transfer can read data
from the slave, write data to the slave or write some data and then read
as a single transaction enclosed in start/stop condition signals.
```ada
I2C_1.Start_Data_Exchange
  (Slave    => 16#1E#,         --  Slave address 0 .. 0x7F
   Buffer   => Buffer'Address, --  Buffer to read/write
   Write    => 1,              --  Number of bytes to write
   Read     => Buffer'Length,  --  Number of bytes to read
   Callback => Done);
```

The callback is called when the transfer is complete.

If the bus is locked (e.g. a slave is holding SDA or SCL low forever),
the callback will never fire. Detecting and handling this situation -
for example by checking `Is_Bus_Busy` before starting a transfer and
enforcing a deadline with a watchdog or timeout — is the responsibility
of the caller.

#### I2C DMA

The DMA variant is useful for larger transfers and reduces CPU load during
data movement. Instantiate `STM32.I2C.DMA_I2C_1`, configure the pins and bus
speed, then use `Start_Data_Exchange` in the same way as the interrupt-driven
variant.

```ada
with STM32.I2C.DMA_I2C_1;

procedure Main is
  package I2C_1 is new STM32.I2C.DMA_I2C_1 (Priority => 241);
begin
  I2C_1.Configure
   (SDA   => (STM32.PB, 7),
    SCL   => (STM32.PB, 8),
    Speed => 400_000);
end Main;
```

Transfer completion is reported through the callback passed to
`Start_Data_Exchange`. Use `Has_Error` after completion to check whether the
last transfer failed.

#### Bus recovery

A slave can lock up the I2C bus by holding SDA low after an interrupted
transaction (power glitch, MCU reset mid-transfer, etc.). In that state
`Is_Bus_Busy` returns `True` and no new transfer can start.

Call `Recover_Bus` to recover. It performs next steps:

1. The I2C peripheral is reset.
2. The driver bit-bangs up to 9 SCL pulses (with SDA low) until the slave
   accepts the implicit NACK and releases the bus.
3. The peripheral is re-enabled.

```ada
if I2C_1.Is_Bus_Busy then
   I2C_1.Recover_Bus
     (SCL   => (STM32.PB, 8),
      SDA   => (STM32.PB, 7),
      Speed => 400_000);
end if;
```

The procedure takes approximately 9.5 clock cycles at the requested speed.
After it returns, check `Is_Bus_Busy` again and resume normal operation.

### SPI

The SPI driver provides three variants:

- Polling: `STM32.Polling.SPI_1` .. `SPI_5`
- Interrupt-driven: `STM32.SPI.SPI_1` .. `SPI_5`
- DMA-assisted: `STM32.SPI.DMA_SPI_1` .. `DMA_SPI_5`

#### SPI Polling

The polling API is the simplest way to talk to SPI_1 when transfers are
short and callbacks are not needed. Use `Configure` once, then `Send` and
`Receive` to exchange bytes synchronously.

`Receive` returns the byte that the slave shifted out during the previous
clocked transfer initiated by the master with `Send`. To receive the next
byte from the slave, the master must generate more SPI clocks by calling
`Send` again (usually with a dummy byte such as `16#00#`).

So if you need to send one request byte and read one response byte, do two
`Send` + `Receive` steps: first for the request phase, second for the
response phase.

```ada
with Interfaces;
with STM32.Polling.SPI_1;

procedure Main is
   package SPI renames STM32.Polling.SPI_1;
   Value : Interfaces.Unsigned_8;
begin
   SPI.Configure
     (SCK   => (STM32.PB, 3),
      MISO  => (STM32.PB, 4),
      MOSI  => (STM32.PB, 5),
      Speed => 3_000_000,
      Mode  => 3);

   --  Send request byte and read the simultaneously shifted byte
   SPI.Send (16#9F#);
   SPI.Receive (Value);

   --  Clock out one more byte to receive the response byte
   SPI.Send (16#00#);
   SPI.Receive (Value);
end Main;
```

#### SPI Interrupts and DMA

Configure an SPI device by specifying SCK, MISO, MOSI pins, and the speed:

```ada
SPI_1.Configure
  (SCK   => (STM32.PB, 3),
   MISO  => (STM32.PB, 4),
   MOSI  => (STM32.PB, 5),
   Speed => 2_800_000,  --  2.8 MHz
   Mode  => 0);
```

Several SPI devices can be connected to the same SPI bus.
A specific device is activated by a dedicated pin usually called `CS` (Chip Select).
SPI transfers are bidirectional. The user provides data to write in the buffer.
When the transfer is complete the buffer is filled with read data.

Initiate transfers using `Start_Data_Exchange`:

```ada
SPI_1.Start_Data_Exchange
  (CS       => (STM32.PB, 6),
   Buffer   => Buffer'Address,
   Length   => Buffer'Length,
   Done     => Done);
```

The callback is called when the transfer is complete.

### I2S master reception

I2S2 and I2S3 are supported on all three targets (`stm32f4`, `stm32f411`,
`stm32f429disco`), I2S4 and I2S5 on `stm32f411`. Choose one variant per
peripheral:

- Polling: `STM32.Polling.I2S_2` / `I2S_3`
  (also available as `STM32.I2S.Polling_I2S_2` / `Polling_I2S_3`).
- Interrupts: instantiate `STM32.I2S.I2S_2` / `I2S_3` at library level.
- DMA: instantiate `STM32.I2S.DMA_I2S_2` .. `DMA_I2S_5` at library level.

The driver generates CK and WS and receives SD from a slave audio source.
It supports Philips I2S, MSB-justified and LSB-justified standards, either
clock polarity, and these formats:

| Format | Channel slot | Half-words per stereo frame |
| --- | --- | --- |
| `Data_16` | 16 bits | 2 |
| `Data_16_Extended` | 32 bits, 16 bits of data | 2 |
| `Data_24` | 32 bits, 24 bits of data | 4 |
| `Data_32` | 32 bits | 4 |

The driver sets up the I2S clock itself: pass only the desired stereo sample
rate in `Frequency`. `Configure` searches the PLLI2S settings (input divider,
VCO multiplier, I2S divider) and the I2S prescaler that give the closest
rate, programs PLLI2S, and selects it as the I2S clock source. The search
uses the main PLL input (HSE or HSI) and respects the MCU limits (on
`stm32f411` PLLI2S has its own input divider; on the other MCUs it shares
the divider of the main PLL, so configure the main PLL first). External
I2S_CKIN is not used. MCLK output is not provided.

`Configure` never raises. The rate is "best effort": there is an overload with
an `Actual : out Natural` parameter that returns the sample rate really
obtained in Hz (it may differ from `Frequency`). If the rate cannot be set up
at all (or an asynchronous capture is active), `Actual` is 0 and nothing is
changed. The overload without `Actual` ignores the result.

PLLI2S is shared by all I2S peripherals. If it already runs with the settings
found, it is left untouched; otherwise it is reprogrammed, which changes the
clock of any other active I2S peripheral. Use the same rate for several I2S
devices, or configure them before starting captures.

```ada
with STM32;
with STM32.I2S;
with STM32.Polling.I2S_2;

procedure Capture is
   package Audio renames STM32.Polling.I2S_2;
   Buffer : STM32.I2S.Sample_Buffer (1 .. 256);
   Actual : Natural;
begin
   Audio.Configure
     (CK        => (STM32.PB, 13),
      WS        => (STM32.PB, 12),
      SD        => (STM32.PB, 15),
      Frequency => 48_000,
      Actual    => Actual,  --  optional
      Format    => STM32.I2S.Data_24);

   Audio.Receive (Buffer'Address, Buffer'Length);
   if Audio.Has_Error then
      raise Program_Error;
   end if;
end Capture;
```

For IRQ/DMA, configure the device the same way and call
`Audio.Start_Reading (Buffer'Address, Buffer'Length, Done)`. The buffer
must remain available until `Done` is emitted. The callback runs once on
completion or error, in interrupt context; use it to signal a waiting task.
Query `Has_Error` and start the next capture from that task. `Is_Busy` is
also available. Overruns and DMA transfer errors invalidate the capture;
the next `Start_Reading` clears the previous error state.

`Length` always counts 16-bit half-words, not bytes or channel samples,
and must be a multiple of the stereo frame length in the table above.
Buffers must be half-word aligned; invalid lengths, null buffers and
misaligned buffers raise `Constraint_Error`. The driver stores raw data
in wire order: left channel then right channel, with the most significant
half-word first for 24-/32-bit data. For 24-bit audio, the final eight bits
of each channel are padding. No sign extension or sample conversion is done.

Each capture starts and stops the I2S clocks, so successive buffers have
gaps. Polling blocks until completion or overrun. IRQ/DMA report errors
through `Has_Error`; starting or reconfiguring an active asynchronous
capture raises `Program_Error`. Serialize configuration and capture calls.

DMA buffers must reside in DMA-accessible SRAM, outside CCM. The selected
SPI/I2S peripheral, its interrupt, and its DMA stream must not be used by
another driver at the same time. See [DMA streams](#dma-streams) for the
streams used by each I2S peripheral.

#### Continuous I2S capture

The DMA variant can also capture without gaps. `Start_Continuous_Reading`
runs DMA in circular mode over the whole buffer and emits `On_Half` each
time a half of the buffer is filled. `Completed_Halves` counts the filled
halves: when it becomes odd, the first half is ready, when it becomes even,
the second one. If it grows by more than one between two wakeups, the task
was too slow and data was overwritten. The buffer length must give whole
stereo frames in each half (a multiple of 4 half-words for `Data_16`, of 8
for `Data_24`/`Data_32`). The capture runs until `Stop`.

```ada
Audio.Start_Continuous_Reading (Buffer, On_Half);

loop
   Ada.Synchronous_Task_Control.Suspend_Until_True (Signal);
   exit when Audio.Has_Error;
   --  Process the half of Buffer selected by Audio.Completed_Halves mod 2
end loop;

Audio.Stop;
```

An overrun stops the capture and emits `On_Half` once more with
`Has_Error = True`. A DMA transfer error stops the DMA stream; call `Stop`
then.

To capture from several I2S peripherals in phase, pass `Enable => False`:
DMA and the peripheral are armed, but I2S (and its CK/WS clocks) stays off.
Then call `Enable` of each peripheral back to back. `Enable` is a single
register write and not a protected operation, so it can be called from
a protected procedure with a high ceiling, where nothing interrupts the
sequence. All I2S peripherals are clocked by the same PLLI2S, so with the
same configuration they do not drift; only the start offset remains.
See `demos/shared/i2s/i2s_continuous.adb`.

### Timers

#### Basic timer with no compare/capture channel (no GPIO pin)

> TIM6, TIM7

TIM6 and TIM7 are the simplest timer peripherals available on STM32. They
have a minimal feature set:

- **Internal clock only.** The clock source is always the internal APB timer
  clock (`TIMCLK1`); there are no external trigger or encoder inputs.
- **No I/O pins.** TIM6 and TIM7 cannot generate or capture any signals on
  GPIO pins.
- **Upcounting only.** The counter always counts upward from 0.
- **Configurable prescaler.** Use `Set_Prescaler` to assign a raw 16-bit
  prescaler value, or use the convenience procedure `Set_Frequency` to let
  the driver calculate and apply the prescaler for a desired frequency in Hz.

The central event is the **update event**, which fires automatically when the
counter reaches the Auto-Reload value (ARR) and wraps back to zero (counter
overflow). It can also be triggered programmatically at any time by calling
`Update_Generation`, which re-initializes the counter and flushes the
prescaler — useful for an immediate, deterministic restart.

The update event can raise an interrupt or issue a DMA request. Two
`Basic_Settings` fields control this behavior:

- `Update_Request` — when set to `True`, only a counter overflow generates an
  interrupt/DMA request; a software-triggered `Update_Generation` does **not**.
  When `False` (the default), `Update_Generation` also raises the
  interrupt/DMA request.
- `Update_Disable` — when set to `True`, the update event itself is suppressed
  entirely (no interrupt, no DMA, shadow registers are not reloaded), though
  the counter and prescaler are still re-initialized by `Update_Generation`.

A simple basic polling timer example:

```ada
with Ada.Real_Time;
with Ada.Text_IO;
with STM32.Polling.TIM_7;
with STM32.Timer;

procedure Polling_Timer is
   package Timer renames STM32.Polling.TIM_7;
   use type Ada.Real_Time.Time;

   Next : Ada.Real_Time.Time := Ada.Real_Time.Clock;
begin
   Timer.Initialize;  --  Enable timer and reset it
   Timer.Set_Frequency (10_000);  --  Set prescaler to work on 10kHz

   Timer.Configure
     ((Enable => STM32.Timer.True,
       others => <>));
   --  Enable clocking

   loop
      Next := Next + Ada.Real_Time.Seconds (1);
      Ada.Text_IO.Put_Line (Timer.Counter'Image);  --  Print 10_000 each second
      Timer.Update_Generation;  --  Reset Counter and Prescaler
      delay until Next;
   end loop;
end Polling_Timer;
```

#### Generic timer with a single compare/capture channel (1 GPIO pin)

> TIM10, TIM11, TIM13, TIM14

Generic polling timer packages are the simplest general-purpose timer variant
(for example TIM10, TIM11, TIM13, TIM14). They provide one
compare/capture channel (channel 1 only) that can work in one of two
directions:

- Capture (Input): an external signal edge is sampled and the current counter
  value is latched into capture register. This value means
  measured time/position of the selected edge relative to the timer counter.
- Compare (Output): the counter is continuously compared with Compare value. When the
  counter reaches it, an output action is applied according to the selected
  compare mode. In this direction, Compare value is the compare threshold; in PWM modes
  it defines the duty boundary.

For Compare (Output), supported modes are:
Frozen, Active_On_Match, Inactive_On_Match, Toggle_On_Match,
Force_Inactive, Force_Active, PWM_Active, PWM_Inactive.

An extra compare/capture event can be generated by software with
Generate_Event (Compare_Capture => True).

The pin argument in Initialize is usually used for practical I/O and is
typically required for Capture (Input), because input capture needs the timer
channel signal routed from a GPIO pin.

Use a timer-specific polling package when you need PWM generation without
interrupt or DMA support. The following example configures TIM13 channel 1 on
PA6 to blink an LED with 2 second period and 25% duty cycle.

```ada
with STM32.Timer;
with STM32.Timer.Polling_TIM_13;

procedure Polling_PWM_TIM13 is
  package TIM renames STM32.Timer.Polling_TIM_13;
begin
  TIM.Initialize ((1 => (STM32.PA, 6)));  --  TIM13_CH1 on PA6

  TIM.Set_Frequency (2_000);          --  2 kHz counter clock
  TIM.Set_Auto_Reload_Value (4_000);  --  2 second PWM period
  TIM.Set_Compare_Value (1_000);      --  25% duty cycle (0.5 second on)

  TIM.Setup
   (Channel =>
     (Is_Input             => False,
      Active_Level          => 1,
      Compare_Mode          => STM32.Timer.PWM_Active,
      Compare_Value_Preload => True,
      Fast_PWM              => False));

  TIM.Configure
    (Setting => (Enable => STM32.Timer.True, others => <>));

  TIM.Generate_Event (Update => True);

  loop
    delay 1.0;
  end loop;
end Polling_PWM_TIM13;
```

#### Generic timer with 2 compare/capture channels

> TIM9, TIM12

These timers provide 2 compare/capture channels. They also support a new
trigger event in addition to update and compare/capture events, which can
be generated with `Generate_Event (Trigger => True)`.

Additionally, they support slave configuration where the timer's operation
is controlled by another timer or an external signal. The `Setup`
procedure is used to configure this behavior.
The following slave modes are available:
- `Reset` - A rising edge of the selected trigger input reinitializes the
  counter and generates an update of the registers.
- `Gated` - The counter clock is enabled when the trigger input is high.
  The counter stops (but is not reset) as soon as the trigger becomes low.
- `Trigger` - The counter starts on a rising edge of the trigger (but it
  is not reset). Only the start of the counter is controlled.
- `External_Clock` - Rising edges of the selected trigger clock the counter.

The trigger input specifies the source of the trigger signal:
- `Other_Timer` - Internal trigger from another timer connected to this timer.
- `Edge_Detected` - TI1 edge detector.
- `Filtered_Timer_Input` - Filtered timer input 1 or 2 (TI1FP1 or TI2FP2).

`Trigger_Input` has two distinct uses in `TIM9` and `TIM12`:

- As the timer trigger source in `Setup (Slave_Mode => ..., Trigger_Input => ...)`.
  In this role it controls the slave-mode controller.
- As the input source for a capture/compare channel configured for input
  capture with `Use_Trigger_Input => True`. In this role the channel captures
  events from `TRC` instead of directly from `TI1` or `TI2`.

This means a single `Trigger_Input` selection can both control the timer
through `Slave_Mode` and feed capture channel(s) that use `TRC`.

Here is an example of Master/Slave timer configuration in Gated mode:

```ada
begin
   package Slave renames STM32.Timer.Polling_TIM_12;
   package Master renames STM32.Timer.Polling_TIM_13;
begin
   Master.Initialize ((1 => (STM32.PA, 6)));  --  TIM_13_CH1 on PA6

   Master.Set_Frequency (2_000);          --  2 kHz counter clock
   Master.Set_Auto_Reload_Value (399);    --  0.2 second PWM period (5Hz)
   Master.Set_Compare_Value (99);         --  25% duty cycle (0.5 second on)

   Master.Setup
     (Channel =>
        (Is_Input              => False,
         Active_Level          => 1,
         Compare_Mode          => STM32.Timer.PWM_Active,
         Compare_Value_Preload => True,
         Fast_PWM              => False));

   Slave.Initialize ((1 => (STM32.PB, 14)));  --  TIM12_CH1 on PB14

   Slave.Set_Frequency (2_000);          --  2 kHz counter clock
   Slave.Set_Auto_Reload_Value (3);  --  500 Hz second PWM period
   Slave.Set_Compare_Value (1, 2);   --  50% duty cycle (0.5 second on)

   Slave.Setup
     (Slave_Mode    => STM32.Timer.Gated,
      Trigger_Input => (Kind => STM32.Timer.Other_Timer, Timer => 13),
      Channels      =>
        (1 =>
          (Is_Input              => False,
           Active_Level          => 1,
           Compare_Mode          => STM32.Timer.PWM_Active,
           Compare_Value_Preload => True,
           Fast_PWM              => False)));
```

#### Generic timers with 4 compare/capture channels

> TIM2, TIM3 and 32-bit timers TIM4, TIM5

These timers provide 4 compare/capture channels.

New trigger input: External_Trigger.

TBD

#### Advanced timers with 4 compare/capture channels

> TIM1, TIM8

 They also support two additional generated events:
- `Control_Update`  - Capture/Compare control update event
- `Break` - a break event

TBD

#### Basic timer with interrupt

The basic timer can generate an interrupt on update event.
To make it work use `Set_Callback`.

```ada
with Ada.Synchronous_Task_Control;
with Ada.Text_IO;
with STM32.Timer.TIM_7;
with Suspension_Object_Callbacks;

procedure TIM_DMA is
   package TIM is new STM32.Timer.TIM_7 (Priority => 241);

   Lock : aliased Ada.Synchronous_Task_Control.Suspension_Object;
begin
   TIM.Initialize;

   TIM.Set_Frequency (10_000);  --  10kHz
   TIM.Set_Auto_Reload_Value (10_000);  --  Update once a second
   TIM.Update_Generation;  --  Apply settings by restarting timer
   TIM.Set_Callback
    (On_Update => Suspension_Object_Callbacks.Create_Callback (Lock));

   TIM.Configure
     ((Enable => STM32.Timer.True,
       others => <>));

   for J in 100 .. 1E6 loop
      Ada.Text_IO.Put_Line (J'Image);
      Ada.Synchronous_Task_Control.Suspend_Until_True (Lock);
   end loop;
end TIM_DMA;
```

#### PWM with timers

A timer can be configured to generate a PWM (pulse width modulation) signal.
To configure a timer provide a pin to which the PWM signal will be output
and a base frequency.

```ada
TIM_3.Configure_PWM
  (Pin   => (STM32.PC, 8),
   Speed => 1_000_000);  -- 1 MHz (1µs per tick)
```

Start PWM signal generation with `Start_PWM` providing
- period in cycles of base frequency
- duty cycle in cycles of base frequency
- a callback to be called when next PWM parameters could be set.

```ada
TIM_3.Start_PWM
  (Period => 30_000,  -- 30 ms = 30_000 * 1µs
   Duty   => 600,     -- 600 µs = 600 * 1µs
   Done   => Done);
```

#### Timers with DMA

The timer with DMA support can be configured by passing it a pin for each
active channel, the base frequency, and the period and duty values in pulses
of this base frequency. For example

```ada
TIM_3.Configure_PWM
  (Pins   =>
    (1 => (STM32.PA, 6),  --  Channel 1
     2 => (STM32.PC, 7)), --  Channel 2
   Speed  => 1_000_000,   -- 1 MHz (1µs per tick)
   Period => 30_000,      -- 30 ms
   Duty   => 600);        -- 600 µs
```

Now you can start continuous generation of the PWM signal in three
different ways.

* If you need a different period for each pulse, leave the pulse
  width constant you need to call `Start_PWM_With_Period`, passing
  it an array filled with the values of the desired periods and
  a callback. The callback will be called each time half of the
  buffer is transferred to the timer, allowing the user to change
  the values while the next half is being transferred to the timer.

  ```ada
     Buffer : STM32.Timers.Unsigned_16 (1 .. 10) :=
      (2_000, 3_000, others => 1_000);
  begin
     Start_PWM_With_Period (Buffer, Done);
     --  Wait for Done is called, change Buffer (1 .. 5)
  ```

  This will emit 2ms pulse, pause for 28ms, emit 3ms pulse, pause for
  27ms, emit 1ms pulse, pause for 29ms, etc.

* If you need a different pulse width for each pulse, leave the pulse
  period constant you need to call `Start_PWM_With_Duty`, passing
  it an array filled with the values of the desired widthws and
  a callback. Each active channel can have its own pulse width,
  so the array sequentially stores the width values for all active
  channels. Consider next example with two active channels

  ```ada
     Buffer : STM32.Timers.Unsigned_16 (1 .. 10) :=
      (2_000, 3_000, others => 1_000);
  begin
     Start_PWM_With_Duty (Buffer, Done);
     --  Wait for Done is called, change Buffer (1 .. 5)
  ```

  This will emit 2ms pulse, pause for 28ms on `PA6`, at the same time
  emit 3ms pulse, pause for 27ms on `PC7`, then next cyclce is started.

* It is possible to change both the pulse width in each active channel
  and the pulse period (common for all channels) with each pulse, but
  for this, channel 1 must be the first active channel
  (`Pins'First = 1` when calling `Configure_PWM`).
  In this case, the buffer will contain the period and width values
  for all active channels, the next period, and so on.

  ```ada
     Buffer : STM32.Timers.Unsigned_16 (1 .. 12) :=
      (20_000, 2_000, 3_000, others => 1_000);
  begin
     Start_PWM (Buffer, Done);
     --  Wait for Done is called, change Buffer (1 .. 6)
  ```

  This will emit 2ms pulse, pause for 18ms on `PA6`, at the same time
  emit 3ms pulse, pause for 17ms on `PC7`, then next cyclce is started.

To stop generation call `Stop`.

### UID

You can get unique identifier of the device using `UID` and `UID_Image`
functions. They return the same value, but use different types
(`Unsigned_64` and `String (1 .. 8)`).

```ada
Put_Line (STM32.UIDs.UID_Image);
```

### Flash

Procedures for flash memory include:
- `Unlock` and `Lock` for protection control.
- `Erase_Sector` to erase a sector (it returns sector size).
- `Programming` to enable writing.

Note. On STM32F407 the code can't be executed from flash memory while
flash is being written/erased. On STM32F429 the code can be executed
from one flash memory bank while another is being written/erased.

```ada
STM32.Flash.Unlock;

STM32.Flash.Erase_Sector
  (Address => STM32.Flash.Second_Bank,
   Size    => Sector_Size,
   Done    => Done);

-- Wait for the sector to erase, then write:
for J in 1 .. Sector_Size / 4 loop
   STM32.Flash.Programming;
   -- Enable writing into the flash.
   Buffer (J) := 16#AABBCCDD#;
   -- Write a word to 0x800_0000 + J - 1
end loop;

STM32.Flash.Lock;
```

### Flexible static memory controller (FSMC)

This component of STM32F40x/41x processors allows for the management
of static memory, flash memory, and PC Cards. Unlike the FMC in more
advanced MCU models, dynamic memory is not supported. Each type of
memory has its address bank. The controller offers flexible settings
for various operating modes. For instance, extended modes can have
different delays set for read and write operations. It is recommended
to refer to the STM32 Reference Manual (RM0090) for a detailed description
of possible modes and corresponding settings.

**Example**: Configuring Bank_1 for ILI9341 LCD controller:

* half word (16 bit access)
* with write enabled
* distinct read and write timings

```ada
STM32.FSMC.Configure
  (Bank_1 =>
     (1 =>  --  ILI9341 is connected to sub-bank 1
        (Is_Set => True,
         Value  =>
           (Write_Enable  => True,
            Bus_Width     => STM32.FSMC.Half_Word,
            Memory_Type   => STM32.FSMC.SRAM,
            Bus_Turn      => 15,  --  90ns
            Data_Setup    => 57, --  342ns
            Address_Setup => 0,
            Extended      =>
              (STM32.FSMC.Mode_A,
               Write_Bus_Turn      => 3,  --  18ns
               Write_Data_Setup    => 2,  --  12ns
               Write_Address_Setup => 0),
            others        => <>)),
      others => <>));
```

### SDRAM (Flexible memory controller, FMC)

The SDRAM controller in FMC is available on STM32F429. The package
`STM32.SDRAM` provides a straightforward initialization sequence:

1. Configure SDRAM GPIO pins with `Initialize`.
2. Configure bank control and timing parameters with `Configure`.
3. Enable clock configuration mode (`Enable_Clock_Configuration`) and wait.
4. Load SDRAM mode register (`Load_Mode_Register`).
5. Program refresh period (`Set_Refresh_Timer`).

Example (STM32F429-DISCO, IS42S16400J on FMC Bank 2):

```ada
STM32.SDRAM.Initialize (Pins);

STM32.SDRAM.Configure
  (Banks =>
     (2 =>
        (Control =>
           (Read_Pipe_Delay  => 1,
            Burst_Read       => True,
            SDCLK_Period     => 2,
            Write_Protection => False,
            CAS_Latency      => 3,
            Banks            => 4,
            Bus_Width        => 16,
            Row_Bits         => 12,
            Column_Bits      => 8),
         Timing  =>
           (Row_To_Column_Delay     => 2,
            Row_Precharge_Delay     => 2,
            Write_Recovery_Time     => 3,
            Row_Cycle_Delay         => 7,
            Self_Refresh_Time       => 4,
            Exit_Self_Refresh_Delay => 7,
            Load_To_Active_Delay    => 2))));

STM32.SDRAM.Enable_Clock_Configuration (Banks => STM32.SDRAM.Second);
delay 0.01;

STM32.SDRAM.Load_Mode_Register ((2 => 16#230#), Auto_Refresh => 2);
STM32.SDRAM.Set_Refresh_Timer (1406);
```

See `demos/shared/fcm/sdram.adb` for a complete, runnable example.

### RNG

The RNG driver supports two approaches. For a single word or a small number
of words, use polling with `Get_Next` (and optionally `Is_Ready`).
For a larger buffer, use the interrupt-driven generic package and
`Start_Reading`, which fills the buffer and triggers a callback when done.

**Polling example:**
```ada
declare
  Value : Interfaces.Unsigned_32;
begin
  STM32.RNG.Configure;
  STM32.RNG.Get_Next (Value);
end;
```

**Interrupt-driven example:**
```ada
with Ada.Synchronous_Task_Control;
with A0B.Callbacks.Generic_Subprogram;
with STM32.RNG;

procedure Main is
   package Suspension_Object_Callbacks is new
     A0B.Callbacks.Generic_Subprogram
       (Ada.Synchronous_Task_Control.Suspension_Object,
        Ada.Synchronous_Task_Control.Set_True);

   package RNG is new STM32.RNG.Generic_RNG (Priority => 241);

   Buffer : RNG.Unsigned_32_Array (1 .. 256);
   Signal : aliased Ada.Synchronous_Task_Control.Suspension_Object;
   Done   : constant A0B.Callbacks.Callback :=
     Suspension_Object_Callbacks.Create_Callback (Signal);
begin
   STM32.RNG.Configure;
   RNG.Start_Reading (Buffer, Done);
   --  Do anything else while random numbers are being generated
   Ada.Synchronous_Task_Control.Suspend_Until_True (Signal);
   -- Process Buffer here
end Main;
```

### SDIO

The SDIO driver is a low level host controller driver. It sends a command,
receives a response and optionally transfers data blocks. The SD/SDIO
protocol (enumeration, CMD52/CMD53 encoding) belongs to the upper layer
and not included here.
There are three variants with the same command model:

- Polling: `STM32.Polling.SDIO` (renaming of `STM32.SDIO.Polling_SDIO`)
- Interrupt-driven: `STM32.SDIO.Generic_SDIO`
- DMA-assisted: `STM32.SDIO.DMA_SDIO` (DMA2 Stream 3, channel 4,
  peripheral flow control)

The MCU has a single SDIO peripheral, so use only one variant in a program.
Pins are fixed on STM32F40x/STM32F42x: CK = PC12, CMD = PD2,
D0..D3 = PC8..PC11 (D4..D7 = PB8, PB9, PC6, PC7), while F411 has more
choices.

```ada
SDIO.Configure
  (Clock_Pin   => (STM32.PC, 12),
   Command_Pin => (STM32.PD, 2),
   Data_Pins   => ((STM32.PC, 8), (STM32.PC, 9), (STM32.PC, 10), (STM32.PC, 11)),
   Speed       => 400_000);  --  Bus rate
--  Enable and configure SDIO 1-bit bus with given pins and rate

SDIO.Start_Command
  ((Command  => 5,  --  CMD5
    Argument => 0,
    Response => STM32.SDIO.Short_Response_Without_CRC),
   Done);
--  CMD5 has R4 response without CRC.
--  Wait for Done, then check SDIO.Has_Error and STM32.SDIO.Short_Response

SDIO.Set_Bus (Speed => 24_000_000, Width => 4);
--  Switch bus rate and width

SDIO.Start_Command
  (Item   => (Command => 53, Argument => Argument, others => <>),
   Data   =>
     (Direction  => STM32.SDIO.Card_To_Host,
      Block_Size => 64,
      Length     => 64,
      Timeout    => 40_000),  --  In SDIO clock periods - 0.1s
   Buffer => Buffer'Address,  --  Should be word aligned
   Done   => Done);
```

Notes:

- Responses R3/R4 have no CRC; use `Short_Response_Without_CRC` for them,
  so the CRC failure reported by the hardware is ignored.
- Hardware flow control is never enabled (errata ES0182), so in the polling
  and interrupt variants the CPU must keep up with the bus. Keep the bus
  speed moderate there, or use the DMA variant.
- DMA buffers must be word aligned and located outside of the CCM RAM.
- `Enable_Card_Interrupt` arms a one-shot callback for the SDIO card
  interrupt (DAT1). Clear the source in the card and enable it again.

See `demos/shared/sdio` for SDIO card enumeration (written for BCM43362
style WiFi modules) in all three variants.

### DMA streams

A DMA stream can serve only one driver at a time, so drivers sharing a
stream cannot be used together. The table lists the streams (and channels)
used by the DMA variants of the drivers.

| Stream | DMA1 | DMA2 |
| ------ | ---- | ---- |
| 0 | I2C1 RX (ch 1), I2S3 RX (ch 0), SPI3 RX (ch 0), UART5 RX (ch 4), TIM5 (ch 6) | I2S4 RX (ch 4), SPI1 RX (ch 3), SPI4 RX (ch 4) |
| 1 | USART3 RX (ch 4) | SPI4 TX (ch 4), USART6 RX (ch 5), DCMI (ch 1) ¹ |
| 2 | UART4 RX (ch 4), TIM3 (ch 5) | USART1 RX (ch 4) |
| 3 | I2S2 RX (ch 0), SPI2 RX (ch 0), USART3 TX (ch 4) | SDIO (ch 4), SPI5 RX (ch 2) |
| 4 | SPI2 TX (ch 0), UART4 TX (ch 4) | SPI5 TX (ch 2) |
| 5 | SPI3 TX (ch 0), USART2 RX (ch 4) | I2S5 RX (ch 7), SPI1 TX (ch 3) |
| 6 | USART2 TX (ch 4) | USART6 TX (ch 5) |
| 7 | I2C1 TX (ch 1), UART5 TX (ch 4) | USART1 TX (ch 4), DCMI (ch 1) ¹ |

¹ DCMI takes the stream as a generic formal: DMA2 stream 1 or 7.

Not every driver is available for every MCU: SPI4 is built for `stm32f411`
and `stm32f429disco`, SPI5 for `stm32f429disco`, I2S4 and I2S5 for
`stm32f411`, USART3, UART4, UART5 and DCMI for `stm32f4` and
`stm32f429disco`.

## Demos

The repository includes board-specific demo crates in `demos/`.

Build all STM32F4 demos:

```shell
alr -C demos/stm32f4 build
```

Build all STM32F429 demos (including SDRAM):

```shell
alr -C demos/stm32f429 build
```

Available demos:

- `uart/uart.adb`: UART polling send/receive example
- `uart/uart_dma.adb`: UART transfer using DMA
- `spi/spi_polling.adb`: SPI transfer using polling
- `spi/spi_dma.adb`: SPI transfer using DMA
- `i2s/i2s_polling.adb`, `i2s/i2s_irq.adb`, `i2s/i2s_dma.adb`: finite I2S2
  master receive captures; adjust `i2s/i2s_board.ads` for the board's pins
- `tim/tim_dma.adb`: Timer PWM generation with DMA updates
- `rtc/rtc_main.adb`: RTC clock/calendar example
- `i2c/i2c.adb`: I2C bus scanner over addresses `0x08 .. 0x77` with UART output
- `fmc/sdram.adb` (STM32F429): FMC SDRAM initialization and memory test loop
- `sdio/sdio_polling.adb`, `sdio/sdio_irq.adb`, `sdio/sdio_dma.adb`: SDIO card
  enumeration (CMD0/5/3/7, CMD52, CMD53) in polling, interrupt and DMA modes

## Maintainer

[@MaximReznik](https://github.com/reznikmm)

## Contribute

Contributions are welcome! Feel free to submit a pull request.

## License

This project is licensed under the Apache 2.0 License with LLVM Exceptions.
See the [LICENSES](LICENSES) files for details.

<!--- To generate stub code from SVD:
svd2ada --use-unsigned-type=Unsigned_32 \
 --package=STM32.Registers --boolean \
 --no-uint-subtypes --no-vfa-on-types --no-defaults \
 --base-types-package=Interfaces \
 -o STM32F429/ ./CMSIS-SVD/ST/STM32F429x.svd
--->
