#!/usr/bin/env python3
#  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
#
#  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

"""Generate the STM32.Pins package variants for STM32F4.

Usage: scripts/gen_pins.py [OUTPUT_DIR]

Writes OUTPUT_DIR/<variant>/stm32-pins.ads, overwriting existing files.
OUTPUT_DIR defaults to source/pins/stm32f4 in this repository. The variant is
selected in gnat/aa_stm32_drivers.gpr.

Pin sets match https://github.com/STMicroelectronics/STM32_open_pin_data
"""

import sys
from pathlib import Path

DEFAULT_OUTPUT = Path(__file__).resolve().parent.parent / "source/pins/stm32f4"


def ports(names):
    """All 16 pins of each port in names."""
    return [(port, index) for port in names for index in range(16)]


PB11 = ("B", 11)
OSC = [("H", 0), ("H", 1)]


def without_pb11(pins):
    return [pin for pin in pins if pin != PB11]


C = ports("AB") + [("C", 13), ("C", 14), ("C", 15)] + OSC
R = ports("ABC") + [("D", 2)] + OSC
V = ports("ABCDE") + OSC
Z = ports("ABCDEFG") + OSC
I = ports("ABCDEFGH") + [("I", index) for index in range(12)]

#  Directory name -> (pins, description)
VARIANTS = {
    "c": (without_pb11(C), "48-pin packages (STM32F4xxC), without PB11"),
    "r": (R, "64-pin packages (STM32F4xxR)"),
    "r_no_pb11": (
        without_pb11(R), "64-pin packages (STM32F4xxR), without PB11"),
    "v": (V, "100-pin packages (STM32F4xxV)"),
    "v_no_pb11": (
        without_pb11(V), "100-pin packages (STM32F4xxV), without PB11"),
    "z": (Z, "144-pin packages (STM32F4xxZ)"),
    "i": (I, "176-pin packages (STM32F4xxI)"),
}

HEADER = """\
--  SPDX-FileCopyrightText: 2026 Max Reznik <reznikmm@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
----------------------------------------------------------------

--  GPIO pins available on {description}.

package STM32.Pins is
   pragma Pure;
   pragma SPARK_Mode (On);

"""


def render(pins, description):
    by_port = {}
    for port, index in pins:
        by_port.setdefault(port, []).append(f"P{port}{index}")

    text = HEADER.format(description=description)

    for names in by_port.values():
        lines = [", ".join(names[j:j + 8]) for j in range(0, len(names), 8)]
        text += "   " + ",\n   ".join(lines) + " : constant Pin;\n\n"

    text += "private\n\n"

    for names in by_port.values():
        for name in names:
            text += f"   {name:<4} : constant Pin := STM32.{name};\n"
        text += "\n"

    return text + "end STM32.Pins;\n"


def main():
    output = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_OUTPUT

    for variant, (pins, description) in VARIANTS.items():
        path = output / variant / "stm32-pins.ads"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(render(pins, description), encoding="utf-8")


if __name__ == "__main__":
    main()
