#!/usr/bin/env python3
import glob, json, os, shutil, subprocess, time

def read_cpu():
    with open("/proc/stat") as f:
        p = list(map(int, f.readline().split()[1:8]))
    return sum(p), p[3] + p[4]

t1, i1 = read_cpu()
time.sleep(0.12)
t2, i2 = read_cpu()
dt = max(1, t2 - t1)
cpu = round(100.0 * (1.0 - (i2 - i1) / dt))

mem = {}
with open("/proc/meminfo") as f:
    for line in f:
        k, v = line.split(":", 1)
        mem[k] = int(v.strip().split()[0])
ram_tot = mem.get("MemTotal", 1)
ram_used = ram_tot - mem.get("MemAvailable", ram_tot)
ram_pct = round(100.0 * ram_used / ram_tot)
ram_gb = f"{ram_used / 1048576:.1f}/{ram_tot / 1048576:.0f}G"

gpu_load, gpu_temp, gpu_vram = 0, 0, "N/A"
nvidia_ok = False
try:
    out = subprocess.check_output(
        ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total",
         "--format=csv,noheader,nounits"],
        stderr=subprocess.DEVNULL, text=True, timeout=1.0
    ).strip().splitlines()[0]
    u, temp, mu, mt = [x.strip() for x in out.split(",")]
    gpu_load = int(float(u))
    gpu_temp = int(float(temp))
    gpu_vram = f"{float(mu)/1024:.1f}/{float(mt)/1024:.0f}G"
    nvidia_ok = True
except Exception:
    pass

if not nvidia_ok:
    for busy_path in sorted(glob.glob("/sys/class/drm/card*/device/gpu_busy_percent")):
        dev = os.path.dirname(busy_path)
        try:
            with open(busy_path) as f:
                gpu_load = int(f.read().strip())
            temps = sorted(glob.glob(os.path.join(dev, "hwmon/hwmon*/temp1_input")))
            if temps:
                with open(temps[0]) as f:
                    gpu_temp = round(int(f.read().strip()) / 1000.0)
            vu_p = os.path.join(dev, "mem_info_vram_used")
            vt_p = os.path.join(dev, "mem_info_vram_total")
            if os.path.exists(vu_p) and os.path.exists(vt_p):
                with open(vu_p) as f1, open(vt_p) as f2:
                    vu = int(f1.read().strip()) / (1024 ** 3)
                    vt = int(f2.read().strip()) / (1024 ** 3)
                    gpu_vram = f"{vu:.1f}/{vt:.0f}G"
            else:
                gpu_vram = "Shared"
            break
        except Exception:
            continue

du = shutil.disk_usage("/")
disk_pct = round(100.0 * du.used / du.total)

with open("/proc/uptime") as f:
    up = int(float(f.readline().split()[0]))
h, m = divmod(up // 60, 60)
uptime = f"{h}h {m:02d}m" if h else f"{m}m"

print(json.dumps({
    "cpu": cpu,
    "ram_pct": ram_pct,
    "ram_txt": ram_gb,
    "gpu_load": gpu_load,
    "gpu_temp": gpu_temp,
    "gpu_vram": gpu_vram,
    "disk_pct": disk_pct,
    "uptime": uptime
}))
