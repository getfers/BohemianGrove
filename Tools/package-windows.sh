#!/usr/bin/env bash
set -euo pipefail

cd Builds/StandaloneWindows64
for file in BohemianGrove.exe UnityPlayer.dll BohemianGrove_Data/globalgamemanagers; do
  if [[ ! -s "$file" ]]; then
    echo "Missing or empty Unity player file: $file" >&2
    exit 1
  fi
done
if [[ ! -s GameAssembly.dll && ! -s MonoBleedingEdge/EmbedRuntime/mono-2.0-bdwgc.dll ]]; then
  echo "Missing Unity scripting runtime" >&2
  exit 1
fi

archive=BohemianGrove-Windows-x64.zip
if [[ -e "../$archive" ]]; then
  echo "Use a clean output directory to avoid mixing builds." >&2
  exit 1
fi
zip -qr "../$archive" . -x '*.pdb' '*_BackUpThisFolder_ButDontShipIt/*' '*_BurstDebugInformation_DoNotShip/*'
cd ..
unzip -tq "$archive"
sha256sum "$archive" > "$archive.sha256"
