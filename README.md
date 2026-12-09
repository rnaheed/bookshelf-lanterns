# Modular Bookshelf Lighting System

**Version 1.0.0 | Ross Naheedy | [naheedy.com/ross](https://naheedy.com/ross)**

A customizable, 3D-printable system for decorating bookshelves with miniature lanterns, illuminated billboards, signs and decorative book-divider blades. The project combines parametric OpenSCAD models, interchangeable accessories and optional low-voltage LED lighting.

The idea is not simply to print a collection of finished objects, but to give makers a platform for creating their own designs. Change dimensions, combine accessories, experiment with artwork and make something that suits your own bookshelf.

## Repository layout

| Directory | Contents |
| --- | --- |
| `scad/` | Parametric OpenSCAD source and supporting modules |
| `stl/` | Ready-to-slice printable components |
| `docs/` | Printing, assembly and customization documentation as it becomes available |
| `svg/` | Included artwork, if any; users can supply their own SVGs |

## Getting started

Use the STL files for existing designs or open the SCAD files in OpenSCAD to customize and export your own components. Keep supporting modules together and ensure SVG paths point to the artwork you intend to use. Not all components are required for every configuration.

The system includes options for shelf-top and front-mounted electronics enclosures, decorative blades, arms, lanterns, signs, billboards and unpowered friction-mounted designs. Electronic components are not included in the digital download.

Print fit-test pieces before committing to a full assembly. Printer tolerances, filament and wiring dimensions can affect the fit of connectors and reflector supports.

**Reflector assembly:** Keep the two LED feed wires independent. If necessary, twist only their very tips together to feed them through the upper bore. Do not force the 14 AWG support into place; it may damage the LED wires. Check electrical continuity and LED operation after insertion.

A detailed, illustrated assembly guide covering the electronics,
wiring, and mechanical assembly is available on the project website.

[Bookshelf Lanterns Assembly Guide](https://naheedy.com/ross/bookshelf-lanterns-assembly-guide/)

Verify the wiring, component ratings and fit before powering an assembly.

## Third-Party Artwork

SVG artwork with filenames beginning with `svgsilh_`
originates from https://svgsilh.com/ and is released
under Creative Commons CC0.

The numeric portion of each filename corresponds to
the original image ID.

Original artwork can be located at:
https://svgsilh.com/image/<ID>.html

Some artwork may have been modified for 3D printing.

## License

Copyright (c) 2026 Ross Naheedy.

Original project material is licensed under [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-nc-sa/4.0/), with separate limited commercial permission for physical products.

You may make, modify and share the licensed material noncommercially under the license terms. Makers may also sell up to four physical products per calendar month under the conditions in [COMMERCIAL_PERMISSION.txt](COMMERCIAL_PERMISSION.txt). The allowance is non-cumulative and applies across all sales channels combined. It does not authorize commercial distribution of digital files.

See [LICENSE.txt](LICENSE.txt) for the full Creative Commons license. Third-party artwork and separately licensed material are excluded from the project license and additional permission; their respective rights and terms apply. Only use artwork you have permission to use.

## Releases and integrity

This repository is the official source for release history and licensing. See [CHANGELOG.md](CHANGELOG.md) for changes. To verify the files of a release, run from its root directory on Linux:

```sh
sha256sum -c SHA256SUMS
```

The manifest verifies file integrity against the published release; it does not by itself establish authorship or an independent timestamp.
