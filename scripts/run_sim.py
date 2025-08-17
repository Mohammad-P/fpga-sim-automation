#!/usr/bin/env python3
# ---- BLOCK 0: imports & constants ------------------------------------------
import os
import sys
import shutil
import subprocess
from pathlib import Path
import yaml
import csv
import html


def parse_lines(lines, pass_prefix="PASS:", err_prefix="ERROR:"):
    """Return (passes, errors) counted from simulator output lines."""
    passes = 0
    errors = 0
    for ln in lines:
        if ln.startswith(pass_prefix):
            passes += 1
        elif ln.startswith(err_prefix):
            errors += 1
    return passes, errors


def write_csv(rows, reports_dir="reports"):
    path = Path(reports_dir) / "results.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    print(f"[report] CSV  -> {path}")
    return path


def write_html(rows, reports_dir="reports"):
    path = Path(reports_dir) / "results.html"
    path.parent.mkdir(parents=True, exist_ok=True)
    cols = list(rows[0].keys())
    # table rows
    trs = "\n".join(
        "<tr>" + "".join(f"<td>{html.escape(str(r[c]))}</td>" for c in cols) + "</tr>" for r in rows
    )
    # full doc
    doc = f"""<!doctype html><meta charset="utf-8">
<h2>Simulation Results</h2>
<table border="1" cellpadding="6" cellspacing="0">
<thead><tr>{''.join(f'<th>{html.escape(c)}</th>' for c in cols)}</tr></thead>
<tbody>
{trs}
</tbody>
</table>
"""
    path.write_text(doc, encoding="utf-8")
    print(f"[report] HTML -> {path}")
    return path


CONFIG_PATH = Path("config/sim.yaml")  # where we read settings from
if __name__ == "__main__":
    # ---- BLOCK 1: load config ------------------------------------------------
    if not CONFIG_PATH.exists():
        print(f"[error] Missing config: {CONFIG_PATH}", file=sys.stderr)
        sys.exit(2)

    with CONFIG_PATH.open() as f:
        cfg = yaml.safe_load(f)

    sim = cfg["simulator"]  # tools & top module, output file, etc.
    paths = cfg["paths"]  # file lists: tb + rtl, reports dir (unused here)
    parsing = cfg["parsing"]  # prefixes "PASS:" / "ERROR:"
    matrix = cfg.get("matrix", [{"name": "default", "plusargs": [], "env": {}}])

    # ---- BLOCK 2: tool checks ------------------------------------------------
    # Ensure 'iverilog' compiler and 'vvp' runner are on PATH
    if shutil.which(sim["tool"]) is None:
        print(
            f"[error] '{sim['tool']}' not found. On Ubuntu: sudo apt install iverilog",
            file=sys.stderr,
        )
        sys.exit(2)
    if shutil.which(sim["runner"]) is None:
        print(
            f"[error] '{sim['runner']}' not found. (It installs with Icarus Verilog)",
            file=sys.stderr,
        )
        sys.exit(2)
    print(f"[ok] Tools found: {sim['tool']} and {sim['runner']}")

    # ---- BLOCK 3: folders for build output ----------------------------------
    Path("build").mkdir(parents=True, exist_ok=True)
    Path(sim["out_exe"]).parent.mkdir(parents=True, exist_ok=True)

    # ---- BLOCK 4: build (compile TB + RTL into one executable) ---------------
    # Order matters: testbench files first, then RTL files.
    files = paths["tb"] + paths["rtl"]
    cmd_build = [sim["tool"], "-g2012", "-o", sim["out_exe"], "-s", sim["top"]] + files
    print("[build]", " ".join(cmd_build))
    subprocess.run(cmd_build, check=True)

# ---- BLOCK 5–8: run all matrix items, summarize, and write reports ----------
rows = []
reports_dir = cfg["paths"].get("reports_dir", "reports")
pass_prefix = parsing.get("pass_prefix", "PASS:")
err_prefix = parsing.get("error_prefix", "ERROR:")

for run_item in matrix:
    name = run_item.get("name", "run")
    plusargs = run_item.get("plusargs", [])
    extraenv = run_item.get("env", {})
    env = os.environ.copy()
    env.update(extraenv)

    # Run (Block 6)
    cmd_run = [sim["runner"], sim["out_exe"]] + sim.get("extra_run_args", []) + plusargs
    print("[run]  ", " ".join(cmd_run))
    proc = subprocess.Popen(
        cmd_run, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=env
    )

    lines = []
    assert proc.stdout is not None
    for line in proc.stdout:
        sys.stdout.write(line)  # live output
        lines.append(line.rstrip("\n"))
    retcode = proc.wait()

    # Parse (Block 7)
    pass_count, err_count = parse_lines(lines, pass_prefix, err_prefix)

    # Per-run summary (console)
    print("\n===== SUMMARY:", name, "=====")
    print(f"PASS lines : {pass_count}")
    print(f"ERROR lines: {err_count}")
    print("===========================")
    print("[result]", "PASS ✅" if err_count == 0 and retcode == 0 else "FAIL ❌")

    # Collect row
    rows.append(
        {
            "run": name,
            "retcode": retcode,
            "passes": pass_count,
            "errors": err_count,
            "status": "PASS" if err_count == 0 and retcode == 0 else "FAIL",
        }
    )

# Write reports if we ran anything
if rows:
    write_csv(rows, reports_dir)
    write_html(rows, reports_dir)
else:
    print("[warn] no matrix items found; nothing to report")
