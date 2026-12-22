"""Writes bookings_2020-01.csv, -02 and -03 next to this file: 100 bookings for each month.

Learners never run it. One seed and only Random.random(), so every Python version writes the same files.
"""

import calendar
import random
from pathlib import Path

HERE = Path(__file__).parent
rng = random.Random(44)


def pick(low: int, high: int) -> int:
    return low + int(rng.random() * (high - low + 1))


booking_id = 0
for month in (1, 2, 3):
    days = calendar.monthrange(2020, month)[1]
    stamps = sorted((pick(1, days), pick(6, 22), pick(0, 59)) for _ in range(100))
    lines = ["id,user_id,listing_id,created_at,nights,amount"]
    for day, hour, minute in stamps:
        booking_id += 1
        user, listing, nights = pick(1, 40), pick(1, 24), pick(1, 7)
        amount = nights * (20 + listing * 3)
        lines.append(f"{booking_id},{user},{listing},2020-{month:02d}-{day:02d} {hour:02d}:{minute:02d}:00,{nights},{amount}.00")
    (HERE / f"bookings_2020-{month:02d}.csv").write_text("\n".join(lines) + "\n")
