# Facet

A light 3D model viewer for the desktop (Linux and Windows), built like its siblings
[Quire](https://github.com/Quezka/quire), [Ligature](https://github.com/Quezka/ligature) and
[Folio](https://github.com/Quezka/folio). It suits two kinds of model: a figure you want to turn
around and look at, and a technical part whose sizes you need exactly. Since 0.11 the app is written in Rust in
[suite-rs](https://github.com/Quezka/suite-rs) (`crates/facet`); this repository holds its packaging and releases, and the
Python version (frozen at 0.10) in `facet/`.

- **Formats:** STL (binary and text), OBJ (+ colours), PLY, 3MF.
- **Looking:** orbit, pan, zoom to cursor, standard views, perspective or flat view, solid /
  edges / wireframe, smooth shading, a section plane to look inside, a grid with a round step.
- **Measuring:** distance (with ΔX ΔY ΔZ), angle, hole diameter; picked points are exact and
  snap to corners and edges; mm, cm, m or inches.
- **Knowing:** size, volume, surface area, centre of mass, weight in PLA, ABS, steel…, and a
  mesh check (watertight? flipped faces? separate parts?).
- Pictures to a file or the clipboard; English, Italian, Russian; large, high-contrast look.

## Run from source

Facet is written in Rust. The code lives in [suite-rs](https://github.com/Quezka/suite-rs) (`crates/facet`), with the
rest of the suite; this repository holds the release builds, which CI makes from the suite-rs commit in
`suite-rs.ref`, and the frozen Python version in `facet/`, kept only as the reference for file compatibility.

```sh
git clone https://github.com/Quezka/suite-rs && cd suite-rs
cargo run --release -p facet -- --demo
cargo test -p facet
```

Releases (Linux `.deb`, Windows setup) are on the [releases page](https://github.com/Quezka/facet/releases), or
install and update Facet with Quay.

## Keys

| | |
|---|---|
| drag / right-drag or Shift-drag / wheel | turn / move / zoom |
| 1 2 3 4 5 6 7 | front, back, left, right, top, bottom, isometric |
| F | fit the model to the window |
| O / W | flat (orthographic) view / cycle solid-edges-wire |
| Esc | cancel the measurement in progress, then leave the tool |
| Alt+← / Alt+→ or PgUp / PgDn | previous / next model in the folder |
| Ctrl+O, Ctrl+Shift+S, Ctrl+Shift+C | open, save picture, copy picture |

Free software under the GNU General Public License, version 3 or later.
