"""A tiny space garden for previewing Python syntax highlighting."""

from dataclasses import dataclass
from enum import Enum
from math import sqrt
from random import Random


class Season(Enum):
    SPRING = "🌱"
    SUMMER = "☀️"
    AUTUMN = "🍂"


@dataclass(frozen=True)
class Plant:
    name: str
    height_cm: float
    thirsty: bool = False

    @property
    def description(self) -> str:
        status = "needs water" if self.thirsty else "doing great"
        return f"{self.name:<12} {self.height_cm:5.1f} cm · {status}"


def grow_garden(seed: int = 42) -> list[Plant]:
    """Generate a repeatable collection of imaginary plants."""
    random = Random(seed)
    names = ["Moon fern", "Star lily", "Solar mint", "Cloud moss"]

    # Type hints and comparisons are handy for inspecting font ligatures.
    # Try these in a comment too: ->  !=  ==  >=  <=  =>  ===
    return [
        Plant(
            name=name,
            height_cm=round(random.uniform(3.0, 25.0), 1),
            thirsty=index % 2 != 0,
        )
        for index, name in enumerate(names)
    ]


def summarize(plants: list[Plant]) -> dict[str, float]:
    if not plants:
        raise ValueError("The garden needs at least one plant!")

    heights = [plant.height_cm for plant in plants]
    average = sum(heights) / len(heights)
    variance = sum((height - average) ** 2 for height in heights) / len(heights)

    return {
        "average": average,
        "tallest": max(heights),
        "standard_deviation": sqrt(variance),
    }


def main() -> None:
    season = Season.SPRING
    garden = grow_garden()
    banner = """
    SPACE GARDEN
    A little color, a little Python. 
    """

    print(banner.strip())
    print(f"Season {season.value}\n{'─' * 44}")

    for plant in garden:
        marker = "💧" if plant.thirsty else "✨"
        print(f"{marker} {plant.description}")

    try:
        stats = summarize(garden)
    except ValueError as error:
        print(f"Garden error: {error}")
    else:
        print(f"\nAverage height: {stats['average']:.2f} cm")
        print(f"Tallest plant:  {stats['tallest']:.2f} cm")

    # A few more operators and literals to compare across themes.
    tall_plants = [plant.name for plant in garden if plant.height_cm >= 10.0]
    palette = {"leaf": "#A6E3A1", "flower": "#CBA6F7", "water": "#89B4FA"}
    print(f"Tall plants: {', '.join(tall_plants) or 'None yet'}")
    print(f"Palette: {palette}")


if __name__ == "__main__":
    main()
