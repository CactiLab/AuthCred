#!/usr/bin/env python3

from __future__ import annotations

import csv
import json
import re
import statistics
from pathlib import Path
from typing import Any

ROOT = Path("./raw")
RESULTS = ROOT / "results" # change it to your path

KERNELS = ("baseline", "authcred")
CASES = ("qd1-async", "qd32-async", "qd32-normal")


def natural_sort_key(path: Path) -> list[Any]:
    """
    Sort session2 before session10 and r2 before r10.
    """
    relative = str(path.relative_to(RESULTS))

    return [
        int(part) if part.isdigit() else part.lower()
        for part in re.split(r"(\d+)", relative)
    ]


def find_percentile(
    percentiles: dict[str, Any],
    target: float,
) -> float:
    """Return the percentile whose numeric key is closest to target."""
    if not percentiles:
        raise ValueError("No percentile data found")

    key = min(
        percentiles,
        key=lambda item: abs(float(item) - target),
    )

    return float(percentiles[key])


def extract_latency_ns(
    read_stats: dict[str, Any],
) -> tuple[float, float]:
    """
    Return mean and p99 completion latency in nanoseconds.

    Different fio versions may name latency units differently, so handle
    several common JSON formats.
    """
    candidates = (
        ("clat_ns", 1.0),
        ("clat_us", 1_000.0),
        ("clat_usec", 1_000.0),
        ("clat_ms", 1_000_000.0),
        ("clat_msec", 1_000_000.0),
    )

    for key, multiplier in candidates:
        if key not in read_stats:
            continue

        clat = read_stats[key]

        mean_ns = float(clat["mean"]) * multiplier
        p99_ns = (
            find_percentile(clat["percentile"], 99.0)
            * multiplier
        )

        return mean_ns, p99_ns

    raise KeyError(
        "Could not find completion-latency statistics. "
        f"Available keys: {sorted(read_stats.keys())}"
    )


def read_result(path: Path) -> dict[str, float]:
    with path.open("r", encoding="utf-8") as file:
        data = json.load(file)

    jobs = data.get("jobs", [])

    if len(jobs) != 1:
        raise ValueError(
            f"{path}: expected exactly one fio job, found {len(jobs)}"
        )

    job = jobs[0]

    if job.get("error", 0) != 0:
        raise RuntimeError(
            f"{path}: fio error={job['error']}"
        )

    read_stats = job["read"]
    mean_ns, p99_ns = extract_latency_ns(read_stats)

    return {
        "iops": float(read_stats["iops"]),
        "mean_us": mean_ns / 1_000.0,
        "p99_us": p99_ns / 1_000.0,
        "cpu": (
            float(job.get("usr_cpu", 0.0))
            + float(job.get("sys_cpu", 0.0))
        ),
    }


def mean(values: list[float]) -> float:
    return statistics.mean(values)


def stdev(values: list[float]) -> float:
    return statistics.stdev(values) if len(values) > 1 else 0.0


def percent_change(
    baseline: float,
    authcred: float,
    lower_is_better: bool,
) -> float:
    if baseline == 0:
        return float("nan")

    if lower_is_better:
        return (authcred - baseline) / baseline * 100.0

    return (baseline - authcred) / baseline * 100.0


def find_result_files(kernel: str, case: str) -> list[Path]:
    """
    Find every matching result under all session directories.

    Examples:
        results/baseline/session1/qd1-async-r1.json
        results/baseline/session4/qd1-async-r5.json
    """
    paths = list(
        (RESULTS / kernel).glob(f"*/{case}-r*.json")
    )

    paths.sort(key=natural_sort_key)

    if not paths:
        raise RuntimeError(
            f"No result files found for {kernel}/{case}"
        )

    return paths


raw: dict[str, dict[str, list[dict[str, float]]]] = {}
result_paths: dict[str, dict[str, list[Path]]] = {}

for kernel in KERNELS:
    raw[kernel] = {}
    result_paths[kernel] = {}

    for case in CASES:
        paths = find_result_files(kernel, case)

        result_paths[kernel][case] = paths
        raw[kernel][case] = [
            read_result(path)
            for path in paths
        ]

        print(
            f"Loaded {len(paths):2d} runs for "
            f"{kernel:8s} / {case}"
        )


summary_rows: list[dict[str, Any]] = []

for case in CASES:
    baseline_runs = raw["baseline"][case]
    authcred_runs = raw["authcred"][case]

    baseline_count = len(baseline_runs)
    authcred_count = len(authcred_runs)

    if baseline_count != authcred_count:
        print(
            f"WARNING: {case} has unequal sample counts: "
            f"baseline={baseline_count}, "
            f"authcred={authcred_count}"
        )

    baseline_iops_values = [
        run["iops"] for run in baseline_runs
    ]
    authcred_iops_values = [
        run["iops"] for run in authcred_runs
    ]

    baseline_mean_values = [
        run["mean_us"] for run in baseline_runs
    ]
    authcred_mean_values = [
        run["mean_us"] for run in authcred_runs
    ]

    baseline_p99_values = [
        run["p99_us"] for run in baseline_runs
    ]
    authcred_p99_values = [
        run["p99_us"] for run in authcred_runs
    ]

    baseline_cpu_values = [
        run["cpu"] for run in baseline_runs
    ]
    authcred_cpu_values = [
        run["cpu"] for run in authcred_runs
    ]

    baseline_iops = mean(baseline_iops_values)
    authcred_iops = mean(authcred_iops_values)

    baseline_mean = mean(baseline_mean_values)
    authcred_mean = mean(authcred_mean_values)

    baseline_p99 = mean(baseline_p99_values)
    authcred_p99 = mean(authcred_p99_values)

    baseline_cpu = mean(baseline_cpu_values)
    authcred_cpu = mean(authcred_cpu_values)

    summary_rows.append(
        {
            "case": case,
            "baseline_n": baseline_count,
            "authcred_n": authcred_count,

            "baseline_iops": baseline_iops,
            "baseline_iops_sd": stdev(baseline_iops_values),

            "authcred_iops": authcred_iops,
            "authcred_iops_sd": stdev(authcred_iops_values),

            "iops_overhead_pct": percent_change(
                baseline_iops,
                authcred_iops,
                lower_is_better=False,
            ),

            "baseline_mean_us": baseline_mean,
            "baseline_mean_us_sd": stdev(baseline_mean_values),

            "authcred_mean_us": authcred_mean,
            "authcred_mean_us_sd": stdev(authcred_mean_values),

            "mean_latency_overhead_pct": percent_change(
                baseline_mean,
                authcred_mean,
                lower_is_better=True,
            ),

            "baseline_p99_us": baseline_p99,
            "baseline_p99_us_sd": stdev(baseline_p99_values),

            "authcred_p99_us": authcred_p99,
            "authcred_p99_us_sd": stdev(authcred_p99_values),

            "p99_overhead_pct": percent_change(
                baseline_p99,
                authcred_p99,
                lower_is_better=True,
            ),

            "baseline_cpu_pct": baseline_cpu,
            "authcred_cpu_pct": authcred_cpu,
        }
    )


csv_path = ROOT / "summary.csv"

with csv_path.open(
    "w",
    newline="",
    encoding="utf-8",
) as file:
    writer = csv.DictWriter(
        file,
        fieldnames=summary_rows[0].keys(),
    )

    writer.writeheader()
    writer.writerows(summary_rows)


print()
print(
    "| Case | Baseline n | AUTHCRED n | "
    "Baseline IOPS | AUTHCRED IOPS | IOPS overhead | "
    "Baseline mean (us) | AUTHCRED mean (us) | "
    "Baseline p99 (us) | AUTHCRED p99 (us) |"
)

print(
    "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|"
)

for row in summary_rows:
    print(
        f"| {row['case']} "
        f"| {row['baseline_n']} "
        f"| {row['authcred_n']} "
        f"| {row['baseline_iops']:.2f} "
        f"| {row['authcred_iops']:.2f} "
        f"| {row['iops_overhead_pct']:.2f}% "
        f"| {row['baseline_mean_us']:.3f} "
        f"| {row['authcred_mean_us']:.3f} "
        f"| {row['baseline_p99_us']:.3f} "
        f"| {row['authcred_p99_us']:.3f} |"
    )


print()
print(f"CSV written to: {csv_path}")
