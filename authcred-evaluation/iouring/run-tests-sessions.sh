#!/usr/bin/env bash

set -euo pipefail

# Usage:
#   ./run-tests.sh <kernel-label> <session-label> [repetitions]
#
# Examples:
#   ./run-tests.sh baseline session1 5
#   ./run-tests.sh authcred session1 5

if [[ $# -lt 2 || $# -gt 3 ]]; then
    echo "Usage: $0 <kernel-label> <session-label> [repetitions]"
    echo
    echo "Examples:"
    echo "  $0 baseline session1 5"
    echo "  $0 authcred session1 5"
    exit 1
fi

KERNEL_LABEL="$1"
SESSION_LABEL="$2"
REPETITIONS="${3:-5}"

if [[ "$KERNEL_LABEL" != "baseline" &&
      "$KERNEL_LABEL" != "authcred" ]]; then
    echo "Error: kernel label must be baseline or authcred"
    exit 1
fi

if ! [[ "$REPETITIONS" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: repetitions must be a positive integer"
    exit 1
fi

ROOT="$HOME/authcred-io-eval"
TEST_FILE="$ROOT/fio.dat"

OUTPUT_DIR="$ROOT/results/$KERNEL_LABEL/$SESSION_LABEL"

if [[ ! -f "$TEST_FILE" ]]; then
    echo "Error: test file not found:"
    echo "  $TEST_FILE"
    exit 1
fi

# Prevent accidental overwriting of an existing boot session.
if [[ -d "$OUTPUT_DIR" ]] &&
   find "$OUTPUT_DIR" -maxdepth 1 -name '*.json' | grep -q .; then
    echo "Error: this session already contains JSON results:"
    echo "  $OUTPUT_DIR"
    echo
    echo "Choose another session label or remove the old directory."
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

# Record information identifying this particular boot session.
uname -a > "$OUTPUT_DIR/uname.txt"
cat /proc/sys/kernel/random/boot_id > "$OUTPUT_DIR/boot-id.txt"
fio --version > "$OUTPUT_DIR/fio-version.txt"
date --iso-8601=seconds > "$OUTPUT_DIR/test-start-time.txt"

echo "================================================"
echo "Kernel label:  $KERNEL_LABEL"
echo "Session label: $SESSION_LABEL"
echo "Repetitions:   $REPETITIONS"
echo "Boot ID:       $(cat "$OUTPUT_DIR/boot-id.txt")"
echo "Active kernel: $(uname -r)"
echo "Output:        $OUTPUT_DIR"
echo "================================================"
echo
echo "Confirm that this is the intended kernel."
read -r -p "Press Enter to begin, or Ctrl+C to stop."

warm_cache() {
    echo "Warming the 256 MiB test file..."
    dd \
        if="$TEST_FILE" \
        of=/dev/null \
        bs=4M \
        status=none
}

run_case() {
    local case_name="$1"
    local queue_depth="$2"
    local force_async_value="$3"
    local repetition="$4"

    local output_file
    output_file="$OUTPUT_DIR/${case_name}-r${repetition}.json"

    echo
    echo "-----------------------------------------------"
    echo "Kernel:       $KERNEL_LABEL"
    echo "Session:      $SESSION_LABEL"
    echo "Case:         $case_name"
    echo "Repetition:   $repetition / $REPETITIONS"
    echo "Queue depth:  $queue_depth"
    echo "force_async:  $force_async_value"
    echo "Output:       $output_file"
    echo "-----------------------------------------------"

    warm_cache

    fio \
        --name="$case_name" \
        --ioengine=io_uring \
        --force_async="$force_async_value" \
        --filename="$TEST_FILE" \
        --rw=randread \
        --bs=4k \
        --size=256M \
        --direct=0 \
        --invalidate=0 \
        --iodepth="$queue_depth" \
        --numjobs=1 \
        --thread=1 \
        --time_based=1 \
        --runtime=10 \
        --ramp_time=2 \
        --randrepeat=1 \
        --percentile_list=50:95:99 \
        --group_reporting=1 \
        --output-format=json \
        --output="$output_file"

    if [[ ! -s "$output_file" ]]; then
        echo "Error: fio did not produce a result file:"
        echo "  $output_file"
        exit 1
    fi

    # Check fio's job-level error field immediately.
    python - "$output_file" <<'PY'
import json
import sys

path = sys.argv[1]

with open(path, "r", encoding="utf-8") as file:
    data = json.load(file)

errors = [job.get("error", -1) for job in data.get("jobs", [])]

if not errors or any(error != 0 for error in errors):
    raise SystemExit(f"fio reported errors in {path}: {errors}")

print(f"Validated result: {path}")
PY

    sleep 3
}

# Rotate the order so that the same case is not always first.
#
# Repetition 1:
#   qd1-async, qd32-async, qd32-normal
#
# Repetition 2:
#   qd32-async, qd32-normal, qd1-async
#
# Repetition 3:
#   qd32-normal, qd1-async, qd32-async
#
# Repetitions 4 and 5 repeat the rotation.
CASES=(
    "qd1-async:1:1"
    "qd32-async:32:1"
    "qd32-normal:32:0"
)

for repetition in $(seq 1 "$REPETITIONS"); do
    offset=$(( (repetition - 1) % ${#CASES[@]} ))

    for step in 0 1 2; do
        index=$(( (offset + step) % ${#CASES[@]} ))

        IFS=: read -r case_name queue_depth force_async_value \
            <<< "${CASES[$index]}"

        run_case \
            "$case_name" \
            "$queue_depth" \
            "$force_async_value" \
            "$repetition"
    done
done

date --iso-8601=seconds > "$OUTPUT_DIR/test-end-time.txt"

echo
echo "================================================"
echo "Completed:"
echo "  Kernel:  $KERNEL_LABEL"
echo "  Session: $SESSION_LABEL"
echo "  Results: $OUTPUT_DIR"
echo "================================================"
