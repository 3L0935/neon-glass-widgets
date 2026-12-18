#!/usr/bin/env python3
"""Battery levels of every wireless peripheral that can report one, as JSON.

Sources, none of them tied to a particular model:
  * UPower         - Logitech (hidpp), Bluetooth, Sony/Nintendo/Xbox pads... anything the
                     kernel exposes as a power_supply.
  * headsetcontrol - wireless USB headsets (Corsair, SteelSeries, Logitech, HyperX...).
  * HID, read-only - Steam Controller (2026) pucks: their battery report (0x43) is
                     listened to passively, nothing is ever written to the device.
Output: {"devices": [{id, name, kind, level, state, source}]}
"""
import json, os, re, select, shutil, subprocess, sys, time

def run(cmd, timeout=6):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout).stdout
    except Exception:
        return ""

def from_upower():
    out = []
    if not shutil.which("upower"):
        return out
    for path in run(["upower", "-e"]).split():
        if path.endswith("DisplayDevice"):
            continue
        info = run(["upower", "-i", path])
        f, kind = {}, None
        for line in info.splitlines():
            m = re.match(r"\s+([\w-]+):\s+(.*)$", line)
            if m:
                f[m.group(1)] = m.group(2).strip().strip("'")
            elif re.match(r"^  [\w-]+$", line) and kind is None:
                kind = line.strip()
        if kind in (None, "line-power", "battery", "ups") or f.get("power supply") == "yes":
            continue
        try:
            level = round(float(f.get("percentage", "0").rstrip("%")))
        except ValueError:
            continue
        state = f.get("state", "unknown")
        if f.get("present") == "no" or (level == 0 and state == "unknown"):
            continue
        name = f.get("model") or f.get("native-path") or path.rsplit("/", 1)[-1]
        uid = f.get("serial") or f.get("native-path") or path
        out.append(dict(id="upower:" + uid, name=name, kind=kind, level=level, state=state, source="upower"))
    return out

def from_headsetcontrol():
    out = []
    if not shutil.which("headsetcontrol"):
        return out
    try:
        data = json.loads(run(["headsetcontrol", "-o", "json"]) or "{}")
    except ValueError:
        return out
    for d in data.get("devices", []):
        b = d.get("battery") or {}
        st = b.get("status")
        if d.get("status") != "success" or st not in ("BATTERY_AVAILABLE", "BATTERY_CHARGING"):
            continue  # headset off / out of range
        level = b.get("level", -1)
        if level is None or level < 0:
            continue
        out.append(dict(id="hsc:%s:%s" % (d.get("id_vendor"), d.get("id_product")),
                        name=d.get("device") or d.get("product") or "Headset", kind="headset",
                        level=int(level), state="charging" if st == "BATTERY_CHARGING" else "discharging",
                        source="headsetcontrol"))
    return out

# Valve wireless pucks whose HID protocol is known (same ids as SDL's steam_triton driver)
VALVE_PUCKS = {0x1304, 0x1305}
CHARGE = {1: "discharging", 2: "charging", 3: "charging", 4: "fully-charged"}

def from_hid(window=4.5):
    nodes = []
    for h in sorted(os.listdir("/sys/class/hidraw")):
        try:
            ue = open("/sys/class/hidraw/%s/device/uevent" % h).read()
        except OSError:
            continue
        m = re.search(r"HID_ID=\w+:0*([0-9A-Fa-f]+):0*([0-9A-Fa-f]+)", ue)
        n = re.search(r"HID_NAME=(.*)", ue)
        u = re.search(r"HID_UNIQ=(\S+)", ue) or re.search(r"HID_PHYS=.*/(input\d+)", ue)
        if not m or int(m.group(1), 16) != 0x28DE or int(m.group(2), 16) not in VALVE_PUCKS:
            continue
        try:
            fd = os.open("/dev/" + h, os.O_RDONLY | os.O_NONBLOCK)
        except OSError:
            continue
        # stable id across reboots: puck product + its slot (one HID interface per paired pad)
        slot = "%s:%s" % (m.group(2).lower(), u.group(1) if u else h)
        nodes.append((fd, slot, (n.group(1) if n else "Steam Controller").strip()))
    found, fds = {}, {fd: (h, name) for fd, h, name in nodes}
    end = time.time() + window
    try:
        while fds and time.time() < end and len(found) < len(fds):
            ready, _, _ = select.select(list(fds), [], [], 0.5)
            for fd in ready:
                try:
                    b = os.read(fd, 64)
                except OSError:
                    continue
                if len(b) >= 3 and b[0] == 0x43:
                    h, name = fds[fd]
                    name = re.sub(r"\s*(Puck|Dongle)$", "", re.sub(r"^Valve Software\s+", "", name))
                    found[fd] = dict(id="hid:valve:" + h, name=name, kind="gaming-input",
                                     level=min(100, b[2]), state=CHARGE.get(b[1], "unknown"), source="hid")
    finally:
        for fd in list(fds):
            os.close(fd)
    return list(found.values())

def main():
    devices = []
    for src in (from_upower, from_headsetcontrol, from_hid):
        try:
            devices += src()
        except Exception as e:  # one broken source must not hide the others
            print("%s: %s" % (src.__name__, e), file=sys.stderr)
    print(json.dumps({"devices": devices}, ensure_ascii=False))

if __name__ == "__main__":
    main()
