# EzFlow · Beam Designer

A Windows desktop app that takes ETABS concrete beam design results (ACI 318-19) and turns them into practical reinforcement, beam types and a drawing-ready beam schedule.

It is a port of the Excel tool *BEAM DESIGN FROM ETABS-R_4.1* by Dr. Yasser Mourad. In its "Excel" mode it reproduces that workbook value for value. The original workbook is not included in this repository.

## Features

- **Input**
  - ETABS Excel exports: *Point / Beam Object Connectivity* and *Concrete Beam Design Summary*, plus the optional *Flexure / Shear Envelope* tables.
  - A live read-only link to the model open in ETABS, for the whole model or only the selected beams.
- **Auto design**
  - Bottom, top (supports / mid-span), side bars and links.
  - Three bar rules:
    - **Practical**: bars per layer = width / 100, capped by ACI 25.2.1.
    - **ACI max**: as many bars per layer as ACI 25.2.1 allows.
    - **Excel**: the original workbook tables.
- **Torsion** options: the longitudinal torsion bars go top & bottom or to all 4 faces, and the top-mid bars take torsion from the whole span or from mid-span only.
- **Beam types**
  - A new type for each section.
  - Types numbered by concrete size, then by bottom steel (smallest first).
  - Edit the reinforcement of a whole type directly in the Beam Schedule (e.g. `2T20+2T20`, `2L-T10@150`, `T12@150`), or give beams the reinforcement of an existing type of the same section (TYPE cell, Type column or right-click menu). Types are then regrouped and renumbered; Ctrl+Z undoes the edit.
- **Governing load combination and station** shown for every requirement.
- **Plan view**
  - CAD-style controls: zoom at the cursor, pan, click to select.
  - Right-click a beam for its design details, laid out like the ETABS beam design report.
- **Output**
  - A beam schedule sheet in Excel, with link-shape images.
  - An AutoCAD DXF plan with type labels.
  - A PNG plan image.
  - A project file (`.bdp`) that keeps all your edits.

## Install (users)

Download `BeamDesigner-Setup.exe` from **Releases**, run it and click **Install**. No admin rights and no Python are needed, and a desktop icon is created. Close the app before installing an update.

## Build from source

Requirements: Windows and Python 3.12. For the live link, ETABS v20/v21 or later must be installed.

```powershell
git clone <this repository>
cd BeamDesigner
.\build.ps1                      # creates .venv, installs requirements.txt, builds dist\BeamDesigner.exe
```

Run without building:

```powershell
.\.venv\Scripts\python.exe main.py
```

Regression test against the original workbook (you need your own copy of it):

```powershell
.\build.ps1 -Xlsm "path\to\BEAM DESIGN FROM ETABS-R_4.1.xlsm"
```

## Project layout

| Path | Purpose |
|---|---|
| `beam_designer/engine.py` | Requirements, auto design, beam types, schedule |
| `beam_designer/data.py` | Reading ETABS tables (Excel export or live) |
| `beam_designer/etabs_link.py` | ETABS COM API link (read-only) |
| `beam_designer/gui.py` | PySide6 user interface |
| `beam_designer/export.py` | Excel schedule, DXF, project files |
| `beam_designer/section_draw.py` | Link-shape drawings |
| `beam_designer/installer.py` | The exe's built-in install / uninstall |
| `beam_designer/theme.py` | EzFlow visual identity |
| `tests/` | Excel regression and GUI smoke tests |

## Notes

- The ETABS link only reads from the model. It never changes it.
- ETABS computes φVc, Vp, φTth, φTcr and Aoh internally and does not expose them through its API, so they are not shown in the design details.
