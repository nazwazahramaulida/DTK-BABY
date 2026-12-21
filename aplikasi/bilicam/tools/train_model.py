#!/usr/bin/env python3
"""Latih model linear (ridge) dari CSV yang disalin dari aplikasi.

Pemakaian:  python tools/train_model.py data.csv
Butuh:      numpy
"""
import argparse
import csv
import json
import sys

import numpy as np

FEATURES = ["refl_r", "refl_g", "refl_b", "log_rg", "log_bg",
            "lab_l", "lab_a", "lab_b"]
MIN_BABIES = 50  # batas bawah teknis, BUKAN cukup untuk validasi klinis


def fit(x, y, lam):
    mean, scale = x.mean(0), x.std(0)
    scale[scale < 1e-9] = 1.0
    z = (x - mean) / scale
    w = np.linalg.solve(z.T @ z + lam * np.eye(x.shape[1]), z.T @ (y - y.mean()))
    return mean, scale, w, y.mean()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("csv")
    ap.add_argument("--out", default="assets/model/bilirubin_model.json")
    ap.add_argument("--method", default="TSB", choices=["TSB", "TcB"])
    ap.add_argument("--lam", type=float, default=1.0)
    args = ap.parse_args()

    with open(args.csv, newline="", encoding="utf-8-sig") as f:
        rows = [r for r in csv.DictReader(f) if r["method"] == args.method]

    devices = sorted({r["device"].strip().lower() for r in rows})
    if len(devices) > 1:
        sys.exit(f"Data berasal dari beberapa HP {devices}. Latih per tipe HP.")

    ids = np.array([r["baby_id"].strip().lower() for r in rows])
    babies = sorted(set(ids))
    if len(babies) < MIN_BABIES:
        sys.exit(f"Baru {len(babies)} bayi ({args.method}); minimal {MIN_BABIES}.")

    x = np.array([[float(r[n]) for n in FEATURES] for r in rows])
    y = np.array([float(r["reference_mg_dl"]) for r in rows])

    # Leave-one-baby-out: foto bayi yang sama tidak boleh ada di latih dan uji.
    pred = np.empty_like(y)
    baseline = np.empty_like(y)
    for baby in babies:
        test = ids == baby
        mean, scale, w, b = fit(x[~test], y[~test], args.lam)
        pred[test] = (x[test] - mean) / scale @ w + b
        baseline[test] = b
    err = pred - y
    mae = float(np.abs(err).mean())
    base_mae = float(np.abs(baseline - y).mean())
    print(f"Bayi: {len(babies)}  Foto: {len(y)}")
    print(f"MAE validasi: {mae:.2f} mg/dL (tebak rata-rata saja: {base_mae:.2f})")
    print(f"Bias: {err.mean():+.2f}  Batas 95%: +/-{1.96 * err.std():.2f}")
    if mae >= base_mae:
        sys.exit("Model tidak lebih baik dari menebak rata-rata. Tidak disimpan.")

    mean, scale, w, b = fit(x, y, args.lam)
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump({
            "features": FEATURES, "means": mean.tolist(),
            "scales": scale.tolist(), "weights": w.tolist(),
            "intercept": float(b), "mae_mg_dl": mae,
            "babies": len(babies), "device": devices[0],
        }, f, indent=2)
    print(f"Model disimpan di {args.out}")


if __name__ == "__main__":
    main()
