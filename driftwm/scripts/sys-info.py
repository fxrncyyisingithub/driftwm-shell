#!/usr/bin/env python3
"""Vendor-agnostic telemetry collector for the Quickshell M3 dashboard."""
import glob, json, os, shutil, subprocess, time

VENDORS = {"0x10de": "nvidia", "0x1002": "amd", "0x8086": "intel"}


def read_cpu():
    with open("/proc/stat") as f:
        p = list(map(int, f.readline().split()[1:8]))
    return sum(p), p[3] + p[4]


def cpu_usage():
    t1, i1 = read_cpu()
    time.sleep(0.12)
    t2, i2 = read_cpu()
    dt = max(1, t2 - t1)
    return round(100.0 * (1.0 - (i2 - i1) / dt))


def memory():
    mem = {}
    with open("/proc/meminfo") as f:
        for line in f:
            k, v = line.split(":", 1)
            mem[k] = int(v.strip().split()[0])
    total = mem.get("MemTotal", 1)
    used = total - mem.get("MemAvailable", total)
    return (round(100.0 * used / total),
            f"{used / 1048576:.1f}/{total / 1048576:.0f}G")


def gpu_vendor():
    for uevent in sorted(glob.glob("/sys/class/drm/card*/device/uevent")):
        try:
            with open(uevent) as f:
                for line in f:
                    if line.startswith("DRIVER="):
                        drv = line.split("=", 1)[1].strip()
                        if drv in ("nvidia", "nouveau"):
                            return "nvidia", drv
                        if drv == "amdgpu":
                            return "amd", drv
                        if drv in ("i915", "xe"):
                            return "intel", drv
        except Exception:
            continue
    return "unknown", ""


def gpu():
    load, temp, vram, name = 0, 0, "N/A", ""
    vendor, driver = gpu_vendor()

    try:
        out = subprocess.check_output(
            ["nvidia-smi", "--query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total",
             "--format=csv,noheader,nounits"],
            stderr=subprocess.DEVNULL, text=True, timeout=1.0
        ).strip().splitlines()[0]
        name, u, t, mu, mt = [x.strip() for x in out.split(",")]
        load, temp = int(float(u)), int(float(t))
        vram = f"{float(mu) / 1024:.1f}/{float(mt) / 1024:.0f}G"
        return load, temp, vram, name, "nvidia"
    except Exception:
        pass

    for busy_path in sorted(glob.glob("/sys/class/drm/card*/device/gpu_busy_percent")):
        dev = os.path.dirname(busy_path)
        try:
            with open(busy_path) as f:
                load = int(f.read().strip())
            temps = sorted(glob.glob(os.path.join(dev, "hwmon/hwmon*/temp1_input")))
            if temps:
                with open(temps[0]) as f:
                    temp = round(int(f.read().strip()) / 1000.0)
            vu_p = os.path.join(dev, "mem_info_vram_used")
            vt_p = os.path.join(dev, "mem_info_vram_total")
            if os.path.exists(vu_p) and os.path.exists(vt_p):
                with open(vu_p) as f1, open(vt_p) as f2:
                    vu = int(f1.read().strip()) / (1024 ** 3)
                    vt = int(f2.read().strip()) / (1024 ** 3)
                    vram = f"{vu:.1f}/{vt:.0f}G"
            else:
                vram = "Shared"
            for pn in (os.path.join(dev, "product_name"), os.path.join(dev, "device")):
                if not name and os.path.exists(pn):
                    with open(pn) as f:
                        name = f.read().strip()
            break
        except Exception:
            continue

    # Intel / generic: temperature is usually available via hwmon even when the
    # driver does not expose a busy-percent counter.
    if temp == 0:
        for t_path in sorted(glob.glob("/sys/class/drm/card*/device/hwmon/hwmon*/temp1_input")):
            try:
                with open(t_path) as f:
                    temp = round(int(f.read().strip()) / 1000.0)
                break
            except Exception:
                continue

    if not name:
        if vendor == "amd":
            name = "AMD GPU"
        elif vendor == "intel":
            name = "Intel GPU"
        elif vendor == "nvidia":
            name = "NVIDIA GPU"
        else:
            name = "GPU"
    return load, temp, vram, name, vendor


def main():
    cpu = cpu_usage()
    ram_pct, ram_txt = memory()
    gpu_load, gpu_temp, gpu_vram, gpu_name, vendor = gpu()

    du = shutil.disk_usage("/")
    disk_pct = round(100.0 * du.used / du.total)
    disk_txt = f"{du.used / (1024 ** 3):.0f}/{du.total / (1024 ** 3):.0f}G"

    with open("/proc/uptime") as f:
        up = int(float(f.readline().split()[0]))
    h, m = divmod(up // 60, 60)
    uptime = f"{h}h {m:02d}m" if h else f"{m}m"

    try:
        load = list(os.getloadavg())
    except Exception:
        load = [0, 0, 0]

    print(json.dumps({
        "cpu": cpu,
        "ram_pct": ram_pct,
        "ram_txt": ram_txt,
        "gpu_load": gpu_load,
        "gpu_temp": gpu_temp,
        "gpu_vram": gpu_vram,
        "gpu_name": gpu_name,
        "gpu_vendor": vendor,
        "disk_pct": disk_pct,
        "disk_txt": disk_txt,
        "uptime": uptime,
        "load": load,
    }))


if __name__ == "__main__":
    main()
