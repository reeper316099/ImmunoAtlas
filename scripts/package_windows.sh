#!/usr/bin/env bash
# Builds the release app and its installer in dist/. Run in Git Bash on Windows with Inno Setup 6.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(scripts/version.sh)
flutter build windows --release
# The app needs the Visual C++ runtime; ship its DLLs beside the program so users need not install it.
vs=$("/c/Program Files (x86)/Microsoft Visual Studio/Installer/vswhere.exe" -latest -property installationPath | tr -d '\r')
crt=$(ls -d "$(cygpath -u "$vs")"/VC/Redist/MSVC/*/x64/Microsoft.VC*.CRT | sort -V | tail -1)
for dll in msvcp140.dll vcruntime140.dll vcruntime140_1.dll; do
  cp "$crt/$dll" build/windows/x64/runner/Release/
done
# MSYS2_ARG_CONV_EXCL stops Git Bash from rewriting the /D option as a file path.
MSYS2_ARG_CONV_EXCL='*' "/c/Program Files (x86)/Inno Setup 6/ISCC.exe" "/DAppVersion=$version" 'packaging\windows.iss'
