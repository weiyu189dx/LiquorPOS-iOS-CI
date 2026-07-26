#!/usr/bin/env python3
"""Resolve the first available iPhone simulator UDID for CI."""
import json
import sys

data = json.load(sys.stdin)
devices = [
    dev
    for sub in data.get("devices", {}).values()
    for dev in sub
    if dev.get("isAvailable") and "iPhone" in dev.get("name", "")
]
if not devices:
    devices = [
        dev
        for sub in data.get("devices", {}).values()
        for dev in sub
        if dev.get("isAvailable")
    ]
if not devices:
    print("::error::No available iOS simulator found.", file=sys.stderr)
    sys.exit(1)
print(devices[0]["udid"])
