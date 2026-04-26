"""Draws a simple star schema diagram and saves it as docs/star_schema.png.
Run once after schema changes — no need to keep matplotlib installed otherwise.
"""

import os
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

FACT = {
    "title": "fact_trips",
    "fields": [
        "trip_key (PK)",
        "pickup_date_key (FK)",
        "pickup_zone_id (FK)",
        "dropoff_zone_id (FK)",
        "vendor_id (FK)",
        "payment_id (FK)",
        "pickup_hour",
        "passenger_count",
        "trip_distance",
        "trip_duration_minutes",
        "fare_amount",
        "tip_amount",
        "tolls_amount",
        "total_amount",
    ],
}

DIMS = [
    {
        "title": "dim_date",
        "fields": ["date_key (PK)", "full_date", "year", "quarter", "month",
                   "day", "day_of_week", "is_weekend"],
        "pos": (0.5, 5.0),
    },
    {
        "title": "dim_zone",
        "fields": ["zone_id (PK)", "zone_name", "borough", "service_zone"],
        "pos": (10.0, 5.0),
    },
    {
        "title": "dim_vendor",
        "fields": ["vendor_id (PK)", "vendor_name"],
        "pos": (0.5, 0.5),
    },
    {
        "title": "dim_payment",
        "fields": ["payment_id (PK)", "payment_name"],
        "pos": (10.0, 0.5),
    },
]


def draw_table(ax, x, y, title, fields, fill="#ffffff", edge="#333333"):
    # box width/height roughly proportional to content
    width = 3.2
    line_h = 0.22
    height = 0.45 + line_h * len(fields)

    box = FancyBboxPatch(
        (x, y), width, height,
        boxstyle="round,pad=0.02,rounding_size=0.08",
        linewidth=1.5,
        edgecolor=edge,
        facecolor=fill,
    )
    ax.add_patch(box)

    # title bar
    ax.text(x + width / 2, y + height - 0.22, title,
            ha="center", va="center",
            fontsize=11, fontweight="bold", color=edge)
    # divider line
    ax.plot([x + 0.1, x + width - 0.1],
            [y + height - 0.42, y + height - 0.42],
            color=edge, linewidth=0.8)

    for i, fld in enumerate(fields):
        ax.text(x + 0.15, y + height - 0.55 - i * line_h, fld,
                ha="left", va="center", fontsize=8.5, color="#222222")

    # return the centre point so we can draw lines to it
    return (x + width / 2, y + height / 2), width, height


def main():
    fig, ax = plt.subplots(figsize=(13, 8))
    ax.set_xlim(-0.5, 14)
    ax.set_ylim(-0.5, 9)
    ax.set_aspect("equal")
    ax.axis("off")

    # fact in the middle
    fact_x, fact_y = 5.2, 2.8
    fact_centre, fw, fh = draw_table(
        ax, fact_x, fact_y, FACT["title"], FACT["fields"],
        fill="#fff4e6", edge="#cc6600",
    )

    # dims on the corners
    for dim in DIMS:
        dx, dy = dim["pos"]
        dim_centre, _, _ = draw_table(ax, dx, dy, dim["title"], dim["fields"],
                                      fill="#e6f0ff", edge="#1f4e79")
        # line from dim centre to fact centre
        ax.annotate(
            "",
            xy=fact_centre, xytext=dim_centre,
            arrowprops=dict(arrowstyle="-", color="#666666", linewidth=1.2),
        )

    plt.title("NYC Taxi Star Schema — Gold Layer", fontsize=13, pad=20)

    out = os.path.join(os.path.dirname(__file__), "star_schema.png")
    plt.savefig(out, dpi=150, bbox_inches="tight", facecolor="white")
    print(f"saved {out}")


if __name__ == "__main__":
    main()
