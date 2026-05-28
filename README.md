# Aseprite Scripts

A collection of Lua scripts for [Aseprite](https://www.aseprite.org/).

## Installation

1. In Aseprite, open `File > Scripts > Open Scripts Folder`.
2. Copy the `.lua` file(s) from this repo into that folder.
3. Back in Aseprite, run `File > Scripts > Rescan Scripts Folder` (or restart).
4. The scripts appear under `File > Scripts`.

Requires Aseprite v1.2.30 or newer (uses the modern pixel-iterator and `app.pixelColor` APIs).

## Scripts

### replace-color-in-layers.lua

Replaces one color with another across multiple layers at once, instead of one layer at a time.

**Target selection**

- Select one or more layers in the timeline and the replacement runs on all of them.
- Select a **group** and it recurses into the group, applying to every image layer inside (nested groups included).
- If nothing is selected, it falls back to the active layer.

**Dialog options**

| Option | Description |
| --- | --- |
| From | The color to search for (defaults to the foreground color). |
| To | The color to replace it with (defaults to the background color). |
| Tolerance | `0` matches the color exactly. Higher values also match nearby colors. |

**Color mode support**

- **RGB** — tolerance compares the R, G, B, and A channels.
- **Grayscale** — tolerance compares luminance.
- **Indexed** — matches by palette index (tolerance is ignored).

The entire operation is wrapped in a single transaction, so it can be undone in one step (`Ctrl/Cmd+Z`).
