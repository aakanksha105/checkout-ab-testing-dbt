"""Generate a deterministic randomized experiment with simulated orders."""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

rng = random.Random(2026)
seeds = Path(__file__).resolve().parents[1] / "seeds"
seeds.mkdir(exist_ok=True)
with (seeds / "assignments.csv").open("w", newline="") as assignments, (
    seeds / "orders.csv"
).open("w", newline="") as orders:
    assign, order = csv.writer(assignments), csv.writer(orders)
    assign.writerow(["visitor_id", "variant", "assigned_on", "device"])
    order.writerow(["order_id", "visitor_id", "order_on", "amount_usd"])
    for visitor in range(1, 16001):
        variant = rng.choice(["control", "treatment"])
        device = rng.choices(["mobile", "desktop"], [65, 35])[0]
        assigned = date(2026, 9, 1) + timedelta(days=rng.randrange(28))
        assign.writerow([visitor, variant, assigned, device])
        probability = {"mobile": .10, "desktop": .16}[device]
        if variant == "treatment":
            probability += .018
        if rng.random() < probability:
            order.writerow([visitor, visitor, assigned + timedelta(days=rng.randrange(7)),
                            round(rng.uniform(25, 140), 2)])
        elif rng.random() < .02:
            order.writerow([visitor, visitor, assigned + timedelta(days=8), 65])
