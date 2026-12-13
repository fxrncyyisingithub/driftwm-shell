#!/usr/bin/env python3
import json, re, subprocess

def run(cmd):
    try:
        return subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True, timeout=1.5)
    except Exception:
        return ""

default_sink = run(["pactl", "get-default-sink"]).strip()
sinks = []
cur_name = ""
for line in run(["pactl", "list", "sinks"]).splitlines():
    s = line.strip()
    if s.startswith("Name:"):
        cur_name = s.split(":", 1)[1].strip()
    elif s.startswith("Description:") and cur_name:
        sinks.append({
            "name": cur_name,
            "desc": s.split(":", 1)[1].strip(),
            "active": cur_name == default_sink
        })
        cur_name = ""

streams = []
cur = None
for line in run(["pactl", "list", "sink-inputs"]).splitlines():
    m = re.match(r"^Sink Input #(\d+)", line)
    if m:
        if cur:
            streams.append(cur)
        cur = {"id": m.group(1), "name": "App", "vol": 100, "muted": False}
        continue
    if not cur:
        continue
    s = line.strip()
    if s.startswith("Mute:"):
        cur["muted"] = "yes" in s.lower()
    elif s.startswith("Volume:"):
        vm = re.search(r"(\d+)%", s)
        if vm:
            cur["vol"] = int(vm.group(1))
    elif s.startswith("application.name ="):
        cur["name"] = s.split("=", 1)[1].strip().strip('"')
if cur:
    streams.append(cur)

print(json.dumps({"sinks": sinks, "streams": streams}))
