#!/usr/bin/env python3
import sys
import time

import hid

VID = 0x2FC6
PIDS = {
    0xF171: "GLITTER OPERA",  # UAC 2.0 (High-Speed 480 Mb/s)
    0xB0A0: "GLITTER OPERA",  # UAC 1.0 (Full-Speed 12 Mb/s)
    0xF172: "GLITTER OPERA S",  # UAC 2.0 (High-Speed 480 Mb/s)
    0xB0A1: "GLITTER OPERA S",  # UAC 1.0 (Full-Speed 12 Mb/s)
}

AUDIO_FORMAT_MAP = {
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

UAC_MODE_MAP = {
    1: "UAC 1.0",
    2: "UAC 1.0 (Alt)",
    4: "UAC 2.0",
}

OUTPUT_LEVEL_MAP = {
    0: "Low Gain",
    1: "High Gain",
}

FILTER_MAP = {
    0: "Minimum Phase Fast Roll-off (Classic)",
    1: "Linear Phase Fast Roll-off",
    2: "Minimum Phase Slow Roll-off (Phono)",
    3: "Linear Phase Slow Roll-off",
    4: "Non-Oversampling (NOS)",
}

# ---------------------------------------------------------------------------
# ComTrue Native HID Packet & Mailbox Primitives
# ---------------------------------------------------------------------------


def open_opera():
    for pid, name in PIDS.items():
        all_devs = hid.enumerate(VID, pid)
        if not all_devs:
            continue
        devs = [d for d in all_devs if d.get("usage_page") == 0xFF00]
        if not devs:
            devs = [d for d in all_devs if d.get("interface_number") == 2]
        if not devs:
            devs = all_devs
        h = hid.device()
        h.open_path(devs[0]["path"])
        return h, name
    raise RuntimeError("GLITTER OPERA / OPERA S device not found")


def make_packet(cmd, addr, val=0):
    buf = bytearray(64)
    buf[0] = 0x01  # Report ID
    buf[1] = 0x08  # ComTrue Magic 1
    buf[2] = 0xCE  # ComTrue Magic 2
    buf[3] = cmd
    buf[4] = 0x01
    buf[5] = 0x01
    buf[6] = addr
    buf[7] = val
    buf[8] = addr
    buf[9] = val
    return bytes(buf)


def write_reg(h, addr, val, delay=0.005):
    h.send_feature_report(make_packet(0xA0, addr, val))
    if delay > 0:
        time.sleep(delay)


def read_reg(h, addr, delay=0.005):
    h.send_feature_report(make_packet(0xA2, addr, 0))
    for _ in range(50):
        resp = h.get_feature_report(0x01, 65)
        if len(resp) >= 10:
            if resp[3] == 0xA3:
                return resp[9]
            if resp[2] == 0xA3:
                return resp[8]
        if delay > 0:
            time.sleep(delay)
    raise TimeoutError(f"Timeout reading register 0x{addr:02X}")


def mcu_read_xdata(h, addr):
    write_reg(h, 0x00, 0x00)
    write_reg(h, 0x91, (addr >> 8) & 0xFF)
    write_reg(h, 0x92, addr & 0xFF)
    write_reg(h, 0x90, 0xD2)
    for _ in range(30):
        if read_reg(h, 0x90) == 0xD3:
            val = read_reg(h, 0xA0)
            write_reg(h, 0x90, 0x00)
            return val
        time.sleep(0.005)
    raise TimeoutError(f"Timeout reading MCU XDATA 0x{addr:04X}")


def mcu_write_xdata(h, addr, val):
    write_reg(h, 0x00, 0x00)
    write_reg(h, 0x91, (addr >> 8) & 0xFF)
    write_reg(h, 0x92, addr & 0xFF)
    write_reg(h, 0x93, val & 0xFF)
    write_reg(h, 0x90, 0xD0)
    for _ in range(30):
        if read_reg(h, 0x90) == 0xD1:
            write_reg(h, 0x90, 0x00)
            return
        time.sleep(0.005)
    raise TimeoutError(f"Timeout writing MCU XDATA 0x{addr:04X}")


# ---------------------------------------------------------------------------
# Status Display & Read-Only SPI Flash Dump
# ---------------------------------------------------------------------------


def spi_read_jedec_id(h):
    write_reg(h, 0x00, 0x00)
    write_reg(h, 0x90, 0x54)
    for _ in range(30):
        if read_reg(h, 0x90) == 0x55:
            res = tuple(read_reg(h, 0xA0 + i) for i in range(3))
            write_reg(h, 0x90, 0x00)
            return res
        time.sleep(0.005)
    raise TimeoutError("Timeout reading SPI Flash JEDEC ID")


def parse_size(spec: str, default_all=None) -> int:
    s = spec.strip().lower()
    if s == "all":
        if default_all is None:
            raise ValueError(
                "Cannot infer Flash capacity from JEDEC ID; please specify size manually"
            )
        return default_all
    if s.endswith("k"):
        return int(s[:-1], 0) * 1024
    if s.endswith("m"):
        return int(s[:-1], 0) * 1024 * 1024
    return int(s, 0)


def dump_spi_flash(
    h, name, out_path: str, size_spec: str = "64k", start_spec: str = "0"
):
    """Read-only dump of external SPI Flash via code_AA1 command 0x50."""
    mfr, mem_type, cap_code = spi_read_jedec_id(h)
    jedec_cap = (1 << cap_code) if 0x0E <= cap_code <= 0x18 else None
    cap_str = f"{jedec_cap // 1024} KB" if jedec_cap else "Unknown"

    start = parse_size(start_spec)
    size = parse_size(size_spec, jedec_cap)
    if size <= 0:
        raise ValueError("Export size must be greater than 0")

    print(
        f"[{name}] SPI Flash JEDEC ID: {mfr:02X} {mem_type:02X} {cap_code:02X} (Capacity: {cap_str})"
    )
    print(
        f"Dumping: start 0x{start:06X} | size 0x{size:X} ({size} bytes) -> {out_path}"
    )

    out = bytearray()
    t0 = time.monotonic()

    write_reg(h, 0x00, 0x00, delay=0)
    last_hi = None
    last_mid = None

    for offset in range(0, size, 4):
        addr = start + offset
        hi = (addr >> 16) & 0xFF
        mid = (addr >> 8) & 0xFF
        lo = addr & 0xFF

        if hi != last_hi:
            write_reg(h, 0x91, hi, delay=0)
            last_hi = hi
        if mid != last_mid:
            write_reg(h, 0x92, mid, delay=0)
            last_mid = mid
        write_reg(h, 0x93, lo, delay=0)
        write_reg(h, 0x90, 0x50, delay=0)

        for _ in range(100):
            if read_reg(h, 0x90, delay=0) == 0x51:
                break
            time.sleep(0.0005)
        else:
            raise TimeoutError(f"Timeout reading SPI Flash at 0x{addr:06X}")

        chunk = bytes(read_reg(h, 0xA0 + i, delay=0) for i in range(4))
        out.extend(chunk[: min(4, size - offset)])

        done = len(out)
        if done % 1024 == 0 or done == size:
            elapsed = max(time.monotonic() - t0, 1e-3)
            pct = done * 100.0 / size
            rate = done / elapsed
            eta = (size - done) / rate if rate > 0 else 0
            print(
                f"\rProgress: {done:7d}/{size} bytes ({pct:5.1f}%) | {rate:6.0f} B/s | ETA {eta:4.1f}s",
                end="",
                flush=True,
            )

    write_reg(h, 0x90, 0x00, delay=0.005)
    print()
    with open(out_path, "wb") as f:
        f.write(out)
    print(f"Dump complete, saved to: {out_path} ({len(out)} bytes)")


def show_status(h, name: str):
    """Display read-only device status."""
    usb_host = mcu_read_xdata(h, 0x063A)
    stream_active = mcu_read_xdata(h, 0x0636)
    uac_mode = mcu_read_xdata(h, 0x068E)
    fmt_code = mcu_read_xdata(h, 0x0621)
    key_vol = mcu_read_xdata(h, 0x066B)
    out_level = mcu_read_xdata(h, 0x0671)
    filt_mode = mcu_read_xdata(h, 0x0668)

    vol_pct = round(key_vol * 100 / 60)

    print(f"Device Model   : {name}")
    print(f"USB Host       : {'Connected' if usb_host else 'Disconnected'}")
    print(f"Audio Stream   : {'Active / Playing' if stream_active else 'Idle / Muted'}")
    print(f"UAC Mode       : {UAC_MODE_MAP.get(uac_mode, 'Unknown')}")
    print(f"Audio Format   : {AUDIO_FORMAT_MAP.get(fmt_code, 'Unknown')}")
    print(f"Hardware Volume: {vol_pct}%")
    print(f"Output Gain    : {OUTPUT_LEVEL_MAP.get(out_level, 'Unknown')}")
    print(f"Digital Filter : [{filt_mode}] {FILTER_MAP.get(filt_mode, 'Unknown')}")


# ---------------------------------------------------------------------------
# Digital Filter Control (0..4)
# ---------------------------------------------------------------------------


def set_digital_filter(h, name: str, target: int):
    """Trigger firmware main loop to switch digital filter (0..4) and persist to Flash."""
    if target not in FILTER_MAP:
        raise ValueError("Filter mode must be an integer between 0 and 4")

    # Main loop increments XDATA_0668 mod 5, writes I2C, and saves to Flash when XDATA_066E == 1
    mcu_write_xdata(h, 0x0668, (target - 1) % 5)
    mcu_write_xdata(h, 0x066E, 0x01)
    time.sleep(0.05)

    actual = mcu_read_xdata(h, 0x0668)
    print(
        f"[{name}] Digital filter set -> [{actual}] {FILTER_MAP.get(actual, 'Unknown')}"
    )


# ---------------------------------------------------------------------------
# CLI Entrypoint
# ---------------------------------------------------------------------------


def print_usage():
    print("Usage:")
    print("  operasucks                       Show current device status")
    print("  operasucks <0..4>                Set digital filter (persists to Flash)")
    for k, v in FILTER_MAP.items():
        print(f"    {k}: {v}")
    print(
        "  operasucks dump <out.bin> [size] Dump SPI Flash (read-only, e.g. 64k / all)"
    )


def main():
    args = sys.argv[1:]
    if args and args[0] in ("-h", "--help", "help"):
        print_usage()
        return

    h, name = open_opera()
    try:
        if not args:
            show_status(h, name)
        elif len(args) == 2 and args[0].lower() == "filter" and args[1].isdigit():
            set_digital_filter(h, name, int(args[1]))
        elif len(args) == 1 and args[0].isdigit():
            set_digital_filter(h, name, int(args[0]))
        elif args[0] == "dump" and len(args) >= 2:
            out_path = args[1]
            size_spec = args[2] if len(args) >= 3 else "64k"
            start_spec = args[3] if len(args) >= 4 else "0"
            dump_spi_flash(h, name, out_path, size_spec, start_spec)
        else:
            print_usage()
            sys.exit(1)
    finally:
        h.close()


if __name__ == "__main__":
    main()
