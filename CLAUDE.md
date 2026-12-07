# Canvas Transfer — notes for Claude sessions

Read this first. It holds the working agreements that aren't obvious from
the code. The owner has basic Python knowledge: explain plainly, challenge
assumptions, say how confident you are ("likely" / "guessing").

## What's here

- `canvastransfer/` — the Python/PySide6 **prototype** for the Mac (Transfer,
  Color Study, Paints). Tests in `tests/`.
- `ios/CanvasTransferTest/` — the **iPad test app** (SwiftUI, iPadOS 17).
  Not the real app: it tests camera, rectangle detection, Pencil/touch and
  color on the iPad. See its README.
- `docs/design/` — the design: names, decisions, workflow, and HTML
  wireframes for iPad, iPhone and Mac (`screens/*.html`). Use the names in
  its Names table (Canvas photo, Reference, Look, Crop, …).

## Branches and who works where

- Default branch: `claude/app-development-exploration-8b1z4w` (there is no
  `main`). Work is merged into it by pull request.
- **Xcode agent** (on the owner's Mac): Swift work on `ios-test-app`. Push
  after every commit, so work never sits only on the Mac.
- **Cloud sessions**: Python and design work on their own branch, started
  fresh from the default branch.
- Don't change `ios/` from a cloud session while the Xcode agent is active:
  hand it a prompt instead. Two agents on one branch caused diverged
  histories before.
- Merge, don't rebase, when combining someone else's work.

## Running the Python prototype (owner's Mac)

The project folder `~/dev/drawingTransfer` belongs to the Xcode agent. The
prototype runs from a second checkout (a git worktree) of the default branch:

```
cd ~/dev/drawingTransfer-python
source .venv/bin/activate
git fetch origin
git checkout --detach origin/claude/app-development-exploration-8b1z4w
pip install -r requirements.txt
python -m canvastransfer.main
```

Tests: `QT_QPA_PLATFORM=offscreen python -m pytest -q tests/` (on Linux the
Qt system libraries libegl1, libgl1, libxkbcommon0, libfontconfig1 and
libdbus-1-3 are needed). Keep them passing.

## Color mixing — decisions and evidence

- **Personal use only for now.** Mixbox (CC BY-NC) and artistpigments.org
  data (CC BY-NC) are fine for the owner's own version. Licensing is dealt
  with if the app ever goes public; `km_mixing.py` (Kubelka-Munk, free) is
  the fallback for that.
- **Mixbox is the default model.** Tested against the owner's real paint
  (RAW photo, Oct 2026): Old Holland Old Delft Blue + white is clear blue
  (Mixbox ΔE 3.4; Kubelka-Munk goes violet, ΔE 12). Brown Ochre Deep +
  white: neither model is good on hue (the real tint is greyer).
- **Kubelka-Munk** matches spectral.js (shares squared × lightness), checked
  against the artistpigments.org Spectral.js mode. Kept for comparison.
- **Measured spectra aren't worth importing.** artistpigments.org only shows
  curves as images; read off the image, they changed tints by only ~ΔE 2
  versus the guessed curves (both paints tested).
- **Paint strength** (Edit Paint > Strength) is what fixes recipe amounts.
  Measured against Mixbox: Old Delft Blue ×3 (1:3 with white looks like
  the model's 1:1), Brown Ochre Deep ×1. Get more from the owner's tints:
  paint + white at a known ratio, RAW photo, compare at matching lightness.
- **Strength from a photo** (`Strength.swift`) is written but tabled by the
  owner (Nov 2026): its buttons are removed; the code stays. Not tried on real tints.
- **The iPad's paint library is its own copy.** The Paint library edits it
  and saves it on the iPad in the prototype's format; the Mac's paints.json
  isn't changed, and Import paints… (in the Paint library) brings in a newer one.
- Possible next step (not started): replacing a paint's library color with
  one measured from the owner's own masstone.

## iPad app — open work

- **Mac (Catalyst) build** (Dec 2026, branch `claude/mac-catalyst`, written in a cloud
  session, not yet compiled): for the owner's wall-mounted iMac (2017 iMac Pro, Intel,
  macOS 15), opening iPad/iPhone projects from iCloud Drive. SUPPORTS_MACCATALYST on, no
  sandbox; Mac camera = Continuity Camera / external / built-in; folder access tolerant
  of a no from startAccessingSecurityScopedResource; minimum window; + → Files and image
  drag-and-drop. Build on the iMac, fix what Xcode reports, then merge into `ios-test-app`.

## iPad app — done

- **Pencil** (Nov 2026, `Pencil.swift`): PencilKit strokes on a sheet over the canvas, drawn into the selected layer when put away (a photo through its corners into its picture; a new "Drawing n" only with no layers). The Eraser cuts any layer the same way, live. No new file format. iPad and iPhone.

- **iPhone** (Nov 2026): the same app (iPad + iPhone, portrait only on the phone), switched by `Theme.isPhone`: tools in a bottom row (+ and Transform / Crop are pop-ups), Layers toggles the side layer panel and the layer bar together, bars stacked into rows. First scope only; the color tools and Paint library aren't on the phone yet.

- **Flatten** (`Flatten.swift`): visible layers as shown into an ordinary "Flattened n", sources hidden. Update was removed (Nov 2026).
- **One workspace** (Nov 2026): no Color tab; Swatches, Simplify and Highlight are in the tool strip, one tool at a time.
- **Paint library** (Nov 2026, `PaintLibraryView.swift`): Paints and Palettes editors like the prototype's.
- **Projects and Gallery** (Nov 2026, `Projects.swift`): one folder per painting in Application Support/Projects (`<id>.ctproj`, the iPad's own layout, not the prototype's); the old single session became "My painting". Kept on the iPad or in a folder picked in Files (e.g. iCloud Drive; a security-scoped bookmark, since the owner's free developer account can't use the iCloud entitlement). The Mac prototype doesn't read this layout. The Gallery is laid out like a new-document screen (Recent / Saved sizes, New project panel with a background: white, black or medium gray).
- **Paints & mixes** (Oct 2026, `Mixbox.swift`, `Mixing.swift`, `Paints.swift`, `ColorPanel.swift`): Mixbox and mixing.py ported, matching the prototype's recipes; paints from its paints.json (Import paints… for a newer one); classic palettes and Favorites only too; swatch sheet PDF in Share. No Kubelka-Munk (not wanted) or Munsell.
