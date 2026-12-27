#!/usr/bin/env python3
# Copyright (C) 2026 Renna42
# Licensed under MIT License
# Super-powered by Gemini 4.0 Neon
from __future__ import annotations

import argparse
import sys
import time
from collections.abc import Iterator
from dataclasses import dataclass
from enum import IntEnum
from typing import Any

import hid

VID = 0x20B1
PID = 0x3032
REPORT_ID = 0x01
WRITE_INTERVAL_S = 0.135  # Firmware drops ACKs below ~127ms
READ_BACKOFF_S = (0.0, 0.6, 1.0)


class Cmd(IntEnum):
    GAIN = 0x02
    FILTER = 0x03
    BALANCE = 0x04
    BRIGHTNESS = 0x06
    SCREEN_TIMEOUT = 0x09
    TUBE = 0x0B
    THEME = 0x0C
    OUTPUT = 0x11  # Notify-only over USB HID
    READ_PAGE = 0xFF


class Page(IntEnum):
    ACK = 0x10
    VERSION = 0x20
    AUDIO = 0x21
    DISPLAY = 0x22


class GainMode(IntEnum):
    LOW = 0
    HIGH = 1


class FilterMode(IntEnum):
    NOS = 0
    OS = 1


class TubeMode(IntEnum):
    TRANSISTOR = 0
    TUBE = 1


class OutputMode(IntEnum):
    HEADPHONE = 0
    LINE = 1
    DIGITAL = 2
    BLUETOOTH = 3


@dataclass(frozen=True, slots=True)
class CommandSpec:
    cmd: Cmd
    page: int
    lo: int = 0
    hi: int = 0
    allowed: tuple[int, ...] | None = None

    def validate(self, value: int) -> None:
        if self.allowed is not None:
            if value not in self.allowed:
                sys.exit(f"Value must be one of: {', '.join(map(str, self.allowed))}")
        elif not (self.lo <= value <= self.hi):
            sys.exit(f"Value must be in {self.lo}..{self.hi}")


COMMANDS: dict[str, CommandSpec] = {
    "gain": CommandSpec(Cmd.GAIN, page=1, lo=0, hi=1),
    "filter": CommandSpec(Cmd.FILTER, page=1, lo=0, hi=1),
    "balance": CommandSpec(Cmd.BALANCE, page=1, lo=-12, hi=12),
    "brightness": CommandSpec(Cmd.BRIGHTNESS, page=2, lo=0, hi=10),
    "screen-timeout": CommandSpec(
        Cmd.SCREEN_TIMEOUT, page=2, allowed=(0, 10, 20, 30, 40, 50, 60)
    ),
    "tube": CommandSpec(Cmd.TUBE, page=1, lo=0, hi=1),
    "theme": CommandSpec(Cmd.THEME, page=2, lo=0, hi=9),
}


def checksum(data: bytes) -> int:
    return (~sum(data)) & 0xFF


def to_signed(byte: int) -> int:
    return byte - 256 if byte > 127 else byte


def is_end_frame(raw: bytes) -> bool:
    return len(raw) >= 2 and raw[0] == REPORT_ID and not any(raw[1:])


def enum_label(enum_cls: type[IntEnum], val: int) -> str:
    try:
        return f"{val}({enum_cls(val).name.lower()})"
    except ValueError:
        return str(val)


def format_timeout(seconds: int) -> str:
    return f"{seconds}s" if seconds else "off"


def format_value(cmd: int, val: int) -> str:
    match cmd:
        case Cmd.GAIN:
            return enum_label(GainMode, val)
        case Cmd.FILTER:
            return enum_label(FilterMode, val)
        case Cmd.TUBE:
            return enum_label(TubeMode, val)
        case Cmd.OUTPUT:
            return enum_label(OutputMode, val)
        case Cmd.BALANCE:
            return f"{to_signed(val):+d}"
        case Cmd.SCREEN_TIMEOUT:
            return format_timeout(val)
        case _:
            return str(val)


def build_packet(cmd: int, value: int) -> bytes:
    payload = bytes((0xAA, 0x55, 0x10, cmd & 0xFF, value & 0xFF, 0x01)) + bytes(33)
    return bytes((REPORT_ID,)) + payload + bytes((checksum(payload),))


@dataclass(frozen=True, slots=True)
class Frame:
    page: int
    data: bytes
    raw: bytes

    @classmethod
    def parse(cls, raw: bytes) -> Frame:
        if len(raw) < 9 or raw[:3] != b"\x01\x55\xaa":
            raise ValueError(f"invalid header: {raw.hex(' ').upper()}")
        if raw[8] != checksum(raw[1:8]):
            raise ValueError(f"checksum mismatch: {raw.hex(' ').upper()}")
        return cls(page=raw[3], data=raw[4:8], raw=raw)

    def format(self) -> str:
        d0, d1, d2, d3 = self.data
        match self.page:
            case Page.VERSION:
                return f"version=v{d0:02X}.{d1:02X}.{d2:02X}"
            case Page.AUDIO:
                return (
                    f"tube={enum_label(TubeMode, d0)} "
                    f"gain={enum_label(GainMode, d1)} "
                    f"filter={enum_label(FilterMode, d2)} "
                    f"balance={to_signed(d3):+d}"
                )
            case Page.DISPLAY:
                return (
                    f"brightness={d0} "
                    f"screen-timeout={format_timeout(d1)} "
                    f"theme={d2}"
                )
            case Page.ACK:
                try:
                    name = Cmd(d0).name.lower().replace("_", "-")
                except ValueError:
                    name = f"0x{d0:02X}"
                return f"ack {name}={format_value(d0, d1)}"
            case _:
                return f"page_0x{self.page:02X}={self.data.hex(' ').upper()}"


def find_device() -> dict[str, Any]:
    devices = hid.enumerate(VID, PID)
    if not devices:
        sys.exit(f"EC Zero T Crossover ({VID:04X}:{PID:04X}) not found.")

    for pred in (
        lambda d: d["usage_page"] == 0x0001 and d["usage"] == 0x0080,
        lambda d: d["usage_page"] >= 0xFF00,
        lambda d: d["usage_page"] != 0x000C,
    ):
        if match := next((d for d in devices if pred(d)), None):
            return match
    return devices[0]


class CrossoverDevice:
    def __init__(self, info: dict[str, Any], verbose: bool = False) -> None:
        self.info = info
        self.verbose = verbose
        self._dev = hid.device()
        self._last_write = 0.0

    def __enter__(self) -> CrossoverDevice:
        self._dev.open_path(self.info["path"])
        return self

    def __exit__(self, *_: Any) -> None:
        self._dev.close()

    def _log(self, tag: str, raw: bytes) -> None:
        if self.verbose:
            print(f"  [{tag}] {raw.hex(' ').upper()}", file=sys.stderr)

    def drain(self, rounds: int = 16, timeout_ms: int = 15) -> None:
        for _ in range(rounds):
            raw = bytes(self._dev.read(64, timeout_ms))
            if not raw:
                break
            self._log("DRAIN", raw)

    def transact(
        self, cmd: int, value: int, timeout_s: float = 0.6, end_drain_s: float = 0.15
    ) -> list[Frame]:
        self.drain()

        if (
            self._last_write
            and (wait := WRITE_INTERVAL_S - (time.monotonic() - self._last_write)) > 0
        ):
            time.sleep(wait)

        pkt = build_packet(cmd, value)
        self._log("TX", pkt)
        if self._dev.write(pkt) < 0:
            raise OSError("hid.write failed")
        self._last_write = time.monotonic()

        frames: list[Frame] = []
        deadline = time.monotonic() + timeout_s

        while (rem_ms := int((deadline - time.monotonic()) * 1000)) > 0:
            raw = bytes(self._dev.read(64, min(rem_ms, 100)))
            if not raw:
                if frames:
                    break
                continue
            if is_end_frame(raw):
                self._log("END", raw)
                if frames:
                    break
                continue
            self._log("RX", raw)
            if raw[0] == REPORT_ID:
                frames.append(Frame.parse(raw))
                deadline = min(deadline, time.monotonic() + end_drain_s)

        return frames

    def read_page(self, page: int) -> Frame | None:
        for delay in READ_BACKOFF_S:
            if delay:
                time.sleep(delay)
            if frames := self.transact(Cmd.READ_PAGE, page):
                return frames[0]
        return None

    def set_value(self, spec: CommandSpec, value: int) -> Frame | None:
        frames = self.transact(spec.cmd, value & 0xFF)
        return frames[0] if frames else None

    def listen(self, poll_ms: int = 200) -> Iterator[Frame]:
        self.drain()
        while True:
            raw = bytes(self._dev.read(64, poll_ms))
            if not raw or is_end_frame(raw):
                continue
            yield Frame.parse(raw)


def show_summary(dev: CrossoverDevice) -> None:
    p0, p1, p2 = (dev.read_page(i) for i in (0, 1, 2))
    name = dev.info.get("product_string") or "Shanling EC Zero T Crossover"
    print(f"{name} ({VID:04X}:{PID:04X})")

    rows: list[tuple[str, str]] = []
    if p0:
        d0, d1, d2, _ = p0.data
        rows.append(("version", f"v{d0:02X}.{d1:02X}.{d2:02X}"))
    if p1:
        tube, gain, filt, bal = p1.data
        rows.extend(
            (
                ("tube", enum_label(TubeMode, tube)),
                ("gain", enum_label(GainMode, gain)),
                ("filter", enum_label(FilterMode, filt)),
                ("balance", f"{to_signed(bal):+d}"),
            )
        )
    if p2:
        bright, timeout, theme, _ = p2.data
        rows.extend(
            (
                ("brightness", str(bright)),
                ("screen-timeout", format_timeout(timeout)),
                ("theme", str(theme)),
            )
        )

    for key, val in rows:
        print(f"  {key:<15}: {val}")


def cmd_status(args: argparse.Namespace) -> None:
    with CrossoverDevice(find_device(), args.verbose) as dev:
        if not args.pages:
            show_summary(dev)
            return
        for p in (int(x, 0) for x in args.pages.split(",") if x.strip()):
            frame = dev.read_page(p)
            print(f"page {p}: {frame.format() if frame else 'timeout'}")


def cmd_monitor(args: argparse.Namespace) -> None:
    with CrossoverDevice(find_device(), args.verbose) as dev:
        try:
            for frame in dev.listen():
                print(f"[{time.strftime('%H:%M:%S')}] {frame.format()}")
        except KeyboardInterrupt:
            pass


def cmd_set(args: argparse.Namespace) -> None:
    spec = COMMANDS[args.name]
    spec.validate(args.value)

    with CrossoverDevice(find_device(), args.verbose) as dev:
        ack = dev.set_value(spec, args.value)
        print(ack.format() if ack else "ack: timeout")
        if args.verify:
            rb = dev.read_page(spec.page)
            print(f"verify: {rb.format() if rb else 'timeout'}")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Shanling EC Zero T Crossover HID CLI")
    parser.add_argument(
        "-v", "--verbose", action="store_true", help="Dump raw HID frames to stderr"
    )

    sub = parser.add_subparsers(dest="cmd")

    p_status = sub.add_parser("status", help="Show device status")
    p_status.add_argument(
        "--pages", help="Comma-separated raw page numbers (e.g. 0,1,2,3,4)"
    )

    sub.add_parser("monitor", help="Stream unsolicited device reports")

    p_set = sub.add_parser("set", help="Write a device setting")
    p_set.add_argument("name", choices=list(COMMANDS))
    p_set.add_argument("value", type=int)
    p_set.add_argument("--no-verify", dest="verify", action="store_false")
    return parser


def main() -> None:
    args = build_parser().parse_args()
    match args.cmd:
        case None:
            args.pages = None
            cmd_status(args)
        case "status":
            cmd_status(args)
        case "monitor":
            cmd_monitor(args)
        case "set":
            cmd_set(args)


if __name__ == "__main__":
    main()
