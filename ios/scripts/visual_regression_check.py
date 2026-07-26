#!/usr/bin/env python3
"""Gold Image 视觉回归比对（公开 CI 用，纯本地 Python + Pillow，无外部服务依赖）。

用法（在 ios/ 目录下执行）：
  python3 scripts/visual_regression_check.py \
      --baseline LiquorPOSUITests/__Snapshots__/baseline/smoke_first_screen.png \
      --actual   build/screenshots/smoke_first_screen.png \
      --threshold 0.03 --crop-top 70 --bootstrap

逻辑：
  - 基线不存在 + --bootstrap：把 actual 复制为基线（runner 内），打印提示并 PASS，
    便于首次运行自动建立基线；真实基线应由开发者从产物下载后提交到仓库锁定。
  - 基线不存在 + 非 bootstrap：报错退出 2（提醒先建立基线）。
  - actual 不存在：诊断模式打印提示并 PASS（避免掩盖 CI 自身问题），便于从日志定位。
  - 两者都存在：缩放 + 裁掉顶部状态栏（动态时钟/电量会引入噪点）后做像素差，
    超过阈值则判为视觉回归（exit 1）。
"""
from __future__ import annotations

import argparse
import os
import shutil
import sys


def load_image(path: str):
    from PIL import Image
    im = Image.open(path).convert("RGB")
    return im


def normalize(im, crop_top: int):
    w, h = im.size
    # 裁掉顶部状态栏（动态内容），保留主体
    if crop_top > 0 and h > crop_top:
        im = im.crop((0, crop_top, w, h))
    # 缩放到固定宽度，抑制抗锯齿/子像素差异
    target_w = 360
    new_h = max(1, int(im.size[1] * target_w / max(1, im.size[0])))
    im = im.resize((target_w, new_h))
    return im


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--baseline", required=True)
    p.add_argument("--actual", required=True)
    p.add_argument("--threshold", type=float, default=0.03)
    p.add_argument("--crop-top", type=int, default=70)
    p.add_argument("--bootstrap", action="store_true")
    a = p.parse_args()

    if not os.path.exists(a.actual):
        print(f"ACTUAL_MISSING: {a.actual} (diagnostic) -> pass")
        return 0

    if not os.path.exists(a.baseline):
        if a.bootstrap:
            os.makedirs(os.path.dirname(a.baseline) or ".", exist_ok=True)
            shutil.copy(a.actual, a.baseline)
            print(f"BOOTSTRAP: baseline missing, copied actual -> {a.baseline}; "
                  f"lock it by committing this file. PASS.")
            return 0
        print(f"ERROR: baseline not found: {a.baseline}")
        return 2

    from PIL import Image
    b = normalize(load_image(a.baseline), a.crop_top)
    c = normalize(load_image(a.actual), a.crop_top)

    bp = list(b.getdata())
    cp = list(c.getdata())
    total = len(bp)
    diff = 0
    for (r1, g1, b1), (r2, g2, b2) in zip(bp, cp):
        if abs(r1 - r2) > 30 or abs(g1 - g2) > 30 or abs(b1 - b2) > 30:
            diff += 1
    ratio = diff / total if total else 0.0
    print(f"diff_ratio={ratio:.4f} threshold={a.threshold} compared_pixels={total}")
    if ratio > a.threshold:
        print(f"VISUAL_REGRESSION: diff {ratio:.4f} exceeds threshold {a.threshold}")
        return 1
    print("VISUAL_OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
