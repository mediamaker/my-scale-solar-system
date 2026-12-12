# My Scale Solar System

Fly a rocket among the Sun, eight planets, the Moon and Pluto. Try honking when the alien with the pizza sign flies past.

![Flying near Saturn in Godot](docs/saturn.png)

## Play

Open Godot 4.4.1, import `project.godot` from the repository root and press **F5**. The project includes its textures and runs offline.

| Control | Action |
| --- | --- |
| Click a destination or press 0–9 | Fly to the Sun, a planet or the Moon |
| P | Visit Pluto |
| WASD and Q/E | Move horizontally and vertically |
| Arrow keys or right mouse drag | Steer |
| Shift | Boost |
| Space | Return to the selected world |
| M | Compare diameters |
| H | Honk |
| Tab | Toggle the flight display |

## How scale works

[flight.gd](flight.gd) builds each globe from a sphere mesh using Earth’s radius as one unit. Autopilot adjusts its arrival distance to frame each world. The planets stay at fixed, compressed distances and rotate at illustrative speeds. The flight view is a teaching model, not an orbital simulation.

[Print the size chart](docs/printable.pdf) on 45 × 30 cm paper at 100%. Check the 5 cm line with a ruler. A 26 cm Sun makes Earth 2.38 mm wide. The game uses the same ratios in the **M** view.

## Reuse

The original code, scene, shader and printable chart use the [MIT license](LICENSE). Third-party images retain their own terms, including when shown in screenshots. See [Credits.txt](Credits.txt) for sources and modifications.

- Sun, planet and Moon maps except Pluto come from [Solar System Scope](https://www.solarsystemscope.com/textures/) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- The [Pluto map](https://science.nasa.gov/image-detail/amf-pia11707/) is credited to NASA, Johns Hopkins University Applied Physics Laboratory and Southwest Research Institute. See [NASA media guidelines](https://www.nasa.gov/nasa-brand-center/images-and-media/).
