import argparse
import csv
import random
from datetime import datetime, timedelta, timezone
from pathlib import Path


TASK_TYPES = ["onboarding", "trade", "support", "compliance"]
TASK_TYPE_WEIGHTS = [0.30, 0.30, 0.25, 0.15]

STATUS_VALUES = ["completed", "delayed", "failed"]
REGIONS = ["Northeast", "Southeast", "Midwest", "Southwest", "West"]
CHANNELS = ["manual", "automated", "assisted"]
CHANNEL_WEIGHTS = [0.45, 0.30, 0.25]


def weighted_choice(rng: random.Random, items: list[str], weights: list[float]) -> str:
    return rng.choices(items, weights=weights, k=1)[0]


def get_status(rng: random.Random, task_type: str, channel: str, duration_mins: float) -> str:
    # Base status probabilities
    p_failed = 0.08
    p_delayed = 0.18

    # Manual tasks fail/delay more often
    if channel == "manual":
        p_failed += 0.03
        p_delayed += 0.06
    elif channel == "automated":
        p_failed -= 0.03
        p_delayed -= 0.05

    # Onboarding is naturally more delay-prone
    if task_type == "onboarding":
        p_delayed += 0.07
    if task_type == "trade":
        p_delayed -= 0.02

    # Very long tasks are often delayed or failed
    if duration_mins > 150:
        p_failed += 0.08
        p_delayed += 0.12

    p_failed = max(0.02, min(p_failed, 0.30))
    p_delayed = max(0.05, min(p_delayed, 0.50))
    p_completed = max(0.0, 1.0 - p_failed - p_delayed)

    return weighted_choice(rng, STATUS_VALUES, [p_completed, p_delayed, p_failed])


def get_base_duration(rng: random.Random, task_type: str, channel: str) -> float:
    # Task type baseline (minutes): onboarding longer by design
    base_by_type = {
        "onboarding": 110,
        "trade": 40,
        "support": 55,
        "compliance": 75,
    }
    base = base_by_type[task_type]

    # Channel effect: manual slower than automated
    if channel == "manual":
        base *= 1.35
    elif channel == "automated":
        base *= 0.70
    else:  # assisted
        base *= 1.00

    # Random variability
    jitter = rng.lognormvariate(0, 0.35)
    return max(2, base * jitter)


def generate_rows(row_count: int, seed: int) -> list[dict[str, str]]:
    rng = random.Random(seed)
    now = datetime.now(timezone.utc)
    start_range = now - timedelta(days=120)

    advisor_ids = [f"ADV{idx:05d}" for idx in range(1, 401)]
    client_ids = [f"CL{idx:06d}" for idx in range(1, 6001)]

    rows: list[dict[str, str]] = []
    for _ in range(row_count):
        advisor_id = rng.choice(advisor_ids)
        client_id = rng.choice(client_ids)
        task_type = weighted_choice(rng, TASK_TYPES, TASK_TYPE_WEIGHTS)
        channel = weighted_choice(rng, CHANNELS, CHANNEL_WEIGHTS)
        region = rng.choice(REGIONS)

        task_start = start_range + timedelta(seconds=rng.randint(0, int((now - start_range).total_seconds())))
        duration_mins = get_base_duration(rng, task_type, channel)

        # Failed tasks are longer
        status_guess = get_status(rng, task_type, channel, duration_mins)
        if status_guess == "failed":
            duration_mins *= 1.45
        elif status_guess == "delayed":
            duration_mins *= 1.20

        duration_mins = max(2, min(duration_mins, 720))
        task_end = task_start + timedelta(minutes=duration_mins)

        # Recompute status with final duration so logic reflects "failed tasks longer"
        final_status = get_status(rng, task_type, channel, duration_mins)

        rows.append(
            {
                "advisor_id": advisor_id,
                "task_type": task_type,
                "task_start_time": task_start.replace(microsecond=0).isoformat(),
                "task_end_time": task_end.replace(microsecond=0).isoformat(),
                "task_status": final_status,
                "client_id": client_id,
                "region": region,
                "channel": channel,
            }
        )

    return rows


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate synthetic advisor workflow task data.")
    parser.add_argument("--rows", type=int, default=12000, help="Number of rows to generate")
    parser.add_argument("--seed", type=int, default=42, help="Random seed")
    args = parser.parse_args()

    row_count = max(10001, args.rows)
    output_path = Path(__file__).resolve().parent.parent / "data" / "tasks.csv"
    output_path.parent.mkdir(parents=True, exist_ok=True)

    rows = generate_rows(row_count=row_count, seed=args.seed)
    fieldnames = [
        "advisor_id",
        "task_type",
        "task_start_time",
        "task_end_time",
        "task_status",
        "client_id",
        "region",
        "channel",
    ]

    with output_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)

    print(f"Wrote {len(rows)} rows to {output_path}")


if __name__ == "__main__":
    main()
