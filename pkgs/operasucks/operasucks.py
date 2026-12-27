#!/usr/bin/env python3
# Copyright (C) 2026 Renna42
# Licensed under MIT License
# Super-powered by Gemini 4.0 Neon
from __future__ import annotations

import argparse
import struct
import sys
import time
from dataclasses import dataclass
from enum import IntEnum

import hid

VID = 0x2FC6

DEVICES: dict[int, str] = {
    0xF171: "GLITTER OPERA",  # UAC 2.0 (High-Speed 480 Mb/s)
    0xB0A0: "GLITTER OPERA",  # UAC 1.0 (Full-Speed 12 Mb/s)
    0xF172: "GLITTER OPERA S",  # UAC 2.0 (High-Speed 480 Mb/s)
    0xB0A1: "GLITTER OPERA S",  # UAC 1.0 (Full-Speed 12 Mb/s)
}

AUDIO_FORMATS: dict[int, str] = {
    0: "PCM 44.1 kHz",
    1: "PCM 48 kHz",
    2: "PCM 88.2 kHz",
    3: "PCM 96 kHz",
    4: "PCM 176.4 kHz",
    5: "PCM 192 kHz",
    6: "PCM 352.8 kHz",
    7: "PCM 384 kHz",
    8: "PCM 705.6 kHz",
    9: "PCM 768 kHz",
    12: "DoP64",
    13: "DoP128",
    14: "DoP256",
    15: "DoP512",
    16: "DoP64 2.8224 MHz",
    17: "DoP64 3.072 MHz",
    18: "DoP128 5.6448 MHz",
    19: "DoP128 6.144 MHz",
    20: "DoP256 11.2896 MHz",
    21: "DoP256 12.288 MHz",
    30: "Native DSD64",
    31: "Native DSD128",
    32: "Native64 2.8224 MHz",
    33: "Native64 3.072 MHz",
    34: "Native128 5.6448 MHz",
    35: "Native128 6.144 MHz",
    36: "Native256 11.2896 MHz",
    37: "Native256 12.288 MHz",
    38: "Native512 22.5792 MHz",
    39: "Native512 24.576 MHz",
}

UAC_MODES: dict[int, str] = {
    1: "UAC 1.0",
    2: "UAC 1.0 (Alt)",
    4: "UAC 2.0",
}

OUTPUT_GAINS: dict[int, str] = {
    0: "Low Gain",
    1: "High Gain",
}

DIGITAL_FILTERS: dict[int, str] = {
    0: "Minimum Phase Fast Roll-off (Classic)",
    1: "Linear Phase Fast Roll-off",
    2: "Minimum Phase Slow Roll-off (Phono)",
    3: "Linear Phase Slow Roll-off",
    4: "Non-Oversampling (NOS)",
}


class HidCmd(IntEnum):
    WRITE_REG = 0xA0
    READ_REG = 0xA2
    READ_ACK = 0xA3


class McuMailbox(IntEnum):
    IDLE = 0x00
    XDATA_WRITE = 0xD0
    XDATA_WRITE_DONE = 0xD1
    XDATA_READ = 0xD2
    XDATA_READ_DONE = 0xD3


class XdataAddr(IntEnum):
    AUDIO_FORMAT = 0x0621
    USB_CONNECTED = 0x063A
    DIGITAL_FILTER = 0x0668
    HARDWARE_VOLUME = 0x066B
    FILTER_TRIGGER = 0x066E
    OUTPUT_GAIN = 0x0671
    UAC_MODE = 0x068E


class ComTruePacket:
    """Packs and unpacks 64-byte ComTrue vendor HID feature reports."""

    REPORT_ID = 0x01
    MAGIC = (0x08, 0xCE)
    _TX_STRUCT = struct.Struct("<10B54x")
    _RX_STRUCT = struct.Struct("<10B")

    @classmethod
    def encode(cls, cmd: HidCmd, addr: int, val: int = 0) -> bytes:
        return cls._TX_STRUCT.pack(
            cls.REPORT_ID,
            cls.MAGIC[0],
            cls.MAGIC[1],
            int(cmd),
            0x01,
            0x01,
            addr & 0xFF,
            val & 0xFF,
            addr & 0xFF,
            val & 0xFF,
        )

    @classmethod
    def decode_read_response(cls, raw: bytes | bytearray | list[int]) -> int | None:
        buf = bytes(raw)
        if len(buf) < cls._RX_STRUCT.size:
            return None
        fields = cls._RX_STRUCT.unpack_from(buf)
        # Offset shifts by 1 byte depending on whether the OS HID backend includes Report ID
        if fields[3] == HidCmd.READ_ACK:
            return fields[9]
        if fields[2] == HidCmd.READ_ACK:
            return fields[8]
        return None


@dataclass(frozen=True)
class DeviceStatus:
    model: str
    usb_connected: bool
    uac_mode: str
    audio_format: str
    volume_percent: int
    output_gain: str
    filter_index: int
    filter_name: str

    def __str__(self) -> str:
        return "\n".join(
            [
                f"Device Model   : {self.model}",
                f"USB Host       : {'Connected' if self.usb_connected else 'Disconnected'}",
                f"UAC Mode       : {self.uac_mode}",
                f"Audio Format   : {self.audio_format}",
                f"Hardware Volume: {self.volume_percent}%",
                f"Output Gain    : {self.output_gain}",
                f"Digital Filter : [{self.filter_index}] {self.filter_name}",
            ]
        )


class OperaDevice:
    """Context-managed HID controller for GLITTER OPERA / OPERA S."""

    VENDOR_USAGE_PAGE = 0xFF00
    VENDOR_INTERFACE = 2
    MAX_VOLUME_STEPS = 60

    def __init__(self, handle: hid.device, model: str) -> None:
        self._handle = handle
        self.model = model

    @classmethod
    def connect(cls) -> OperaDevice:
        for pid, model in DEVICES.items():
            interfaces = hid.enumerate(VID, pid)
            if not interfaces:
                continue
            target = (
                next(
                    (
                        d
                        for d in interfaces
                        if d.get("usage_page") == cls.VENDOR_USAGE_PAGE
                    ),
                    None,
                )
                or next(
                    (
                        d
                        for d in interfaces
                        if d.get("interface_number") == cls.VENDOR_INTERFACE
                    ),
                    None,
                )
                or interfaces[0]
            )
            handle = hid.device()
            handle.open_path(target["path"])
            return cls(handle, model)
        raise RuntimeError("GLITTER OPERA / OPERA S device not found")

    def close(self) -> None:
        self._handle.close()

    def __enter__(self) -> OperaDevice:
        return self

    def __exit__(self, *_: object) -> None:
        self.close()

    def write_reg(self, addr: int, val: int, delay: float = 0.005) -> None:
        self._handle.send_feature_report(
            ComTruePacket.encode(HidCmd.WRITE_REG, addr, val)
        )
        if delay > 0:
            time.sleep(delay)

    def read_reg(self, addr: int, delay: float = 0.005) -> int:
        self._handle.send_feature_report(ComTruePacket.encode(HidCmd.READ_REG, addr, 0))
        for _ in range(50):
            resp = self._handle.get_feature_report(ComTruePacket.REPORT_ID, 65)
            value = ComTruePacket.decode_read_response(resp)
            if value is not None:
                return value
            if delay > 0:
                time.sleep(delay)
        raise TimeoutError(f"Timeout reading register 0x{addr:02X}")

    def _wait_mailbox(
        self, expected: McuMailbox, retries: int = 30, poll_interval: float = 0.005
    ) -> None:
        for _ in range(retries):
            if (
                self.read_reg(0x90, delay=0 if poll_interval < 0.005 else 0.005)
                == expected
            ):
                return
            if poll_interval > 0:
                time.sleep(poll_interval)
        raise TimeoutError(f"Timeout waiting for MCU mailbox state 0x{expected:02X}")

    def read_xdata(self, addr: int) -> int:
        self.write_reg(0x00, 0x00)
        self.write_reg(0x91, (addr >> 8) & 0xFF)
        self.write_reg(0x92, addr & 0xFF)
        self.write_reg(0x90, McuMailbox.XDATA_READ)
        self._wait_mailbox(McuMailbox.XDATA_READ_DONE)
        val = self.read_reg(0xA0)
        self.write_reg(0x90, McuMailbox.IDLE)
        return val

    def write_xdata(self, addr: int, val: int) -> None:
        self.write_reg(0x00, 0x00)
        self.write_reg(0x91, (addr >> 8) & 0xFF)
        self.write_reg(0x92, addr & 0xFF)
        self.write_reg(0x93, val & 0xFF)
        self.write_reg(0x90, McuMailbox.XDATA_WRITE)
        self._wait_mailbox(McuMailbox.XDATA_WRITE_DONE)
        self.write_reg(0x90, McuMailbox.IDLE)

    def get_status(self) -> DeviceStatus:
        usb_host = self.read_xdata(XdataAddr.USB_CONNECTED)
        uac_code = self.read_xdata(XdataAddr.UAC_MODE)
        fmt_code = self.read_xdata(XdataAddr.AUDIO_FORMAT)
        raw_vol = self.read_xdata(XdataAddr.HARDWARE_VOLUME)
        gain_code = self.read_xdata(XdataAddr.OUTPUT_GAIN)
        filt_idx = self.read_xdata(XdataAddr.DIGITAL_FILTER)

        return DeviceStatus(
            model=self.model,
            usb_connected=bool(usb_host),
            uac_mode=UAC_MODES.get(uac_code, "Unknown"),
            audio_format=AUDIO_FORMATS.get(fmt_code, "Unknown"),
            volume_percent=round(raw_vol * 100 / self.MAX_VOLUME_STEPS),
            output_gain=OUTPUT_GAINS.get(gain_code, "Unknown"),
            filter_index=filt_idx,
            filter_name=DIGITAL_FILTERS.get(filt_idx, "Unknown"),
        )

    def set_filter(self, target: int) -> int:
        if target not in DIGITAL_FILTERS:
            raise ValueError("Filter mode must be an integer between 0 and 4")
        # Firmware increments XDATA_0668 mod 5, updates DAC I2C, and persists to Flash when XDATA_066E == 1
        self.write_xdata(XdataAddr.DIGITAL_FILTER, (target - 1) % 5)
        self.write_xdata(XdataAddr.FILTER_TRIGGER, 0x01)
        time.sleep(0.05)
        return self.read_xdata(XdataAddr.DIGITAL_FILTER)


class OperaCLI:
    """Command-line interface for OperaDevice."""

    @classmethod
    def build_parser(cls) -> argparse.ArgumentParser:
        filter_help = "\n".join(f"  {k}: {v}" for k, v in DIGITAL_FILTERS.items())
        parser = argparse.ArgumentParser(
            prog="operasucks",
            description="HID status reader and digital filter controller for GLITTER OPERA / OPERA S.",
            epilog=f"Digital filter modes:\n{filter_help}",
            formatter_class=argparse.RawDescriptionHelpFormatter,
        )
        subparsers = parser.add_subparsers(dest="command")

        subparsers.add_parser(
            "status",
            help="Show current device status (default when no subcommand is given)",
        )

        filter_parser = subparsers.add_parser(
            "filter", help="Set digital filter mode (0..4, persists to Flash)"
        )
        filter_parser.add_argument(
            "mode",
            type=int,
            choices=sorted(DIGITAL_FILTERS.keys()),
            help="Filter index (0..4)",
        )

        return parser

    @classmethod
    def run(cls, argv: list[str] | None = None) -> None:
        raw_args = list(sys.argv[1:] if argv is None else argv)
        if len(raw_args) == 1 and raw_args[0].isdigit():
            raw_args = ["filter", raw_args[0]]

        args = cls.build_parser().parse_args(raw_args)

        with OperaDevice.connect() as dev:
            if args.command in (None, "status"):
                print(dev.get_status())
            elif args.command == "filter":
                actual = dev.set_filter(args.mode)
                print(
                    f"[{dev.model}] Digital filter set -> [{actual}] {DIGITAL_FILTERS.get(actual, 'Unknown')}"
                )


if __name__ == "__main__":
    OperaCLI.run()
