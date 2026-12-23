# Build EzFlow Beam Designer into a single Windows exe (dist\BeamDesigner.exe).
# The same exe is the app and its own installer: renamed to BeamDesigner-Setup.exe it opens the install wizard.
#
#   .\build.ps1                                  # build only
#   .\build.ps1 -Xlsm "path\to\BEAM DESIGN FROM ETABS-R_4.1.xlsm"   # run the Excel regression test first
param([string]$Xlsm = "")

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path .\.venv\Scripts\python.exe)) {
    py -3.12 -m venv .venv
    .\.venv\Scripts\python.exe -m pip install --upgrade pip
    .\.venv\Scripts\python.exe -m pip install -r requirements.txt
}

if ($Xlsm) {
    .\.venv\Scripts\python.exe tests\verify_against_xlsm.py $Xlsm
}

.\.venv\Scripts\python.exe tools\make_icon.py
.\.venv\Scripts\pyinstaller.exe --noconfirm --clean --onefile --windowed --name BeamDesigner `
    --icon beam_designer\assets\app.ico --add-data "beam_designer\assets;beam_designer\assets" `
    --version-file version_info.txt `
    --hidden-import comtypes.client --collect-submodules comtypes `
    --exclude-module tkinter --exclude-module numpy --exclude-module pandas main.py

Copy-Item dist\BeamDesigner.exe dist\BeamDesigner-Setup.exe -Force
Write-Host "Built: dist\BeamDesigner.exe  (installer copy: dist\BeamDesigner-Setup.exe)"
