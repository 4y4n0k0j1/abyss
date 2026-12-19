#!/usr/bin/env bash
# builds .qsb files in a throwaway container, for machines without the Qt qsb tool
set -euo pipefail

engine="$(command -v docker || command -v podman || true)"
if [ -z "$engine" ]; then
    echo "docker or podman is needed" >&2
    exit 1
fi

cd "$(dirname "$0")/../quickshell/shaders"

if [ "$#" -gt 0 ]; then
    sources=("$@")
else
    sources=(*.frag)
fi

"$engine" run --rm -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" -v "$PWD":/work -w /work ubuntu:24.04 bash -c '
    set -e
    apt-get update -qq
    apt-get install -y -qq qt6-shader-baker > /dev/null
    qsb="$(command -v qsb || echo /usr/lib/qt6/bin/qsb)"
    for src in "$@"; do
        "$qsb" --glsl "100 es,120,150" --hlsl 50 --msl 12 -o "${src}.qsb" "$src"
        chown "$HOST_UID:$HOST_GID" "${src}.qsb" || true
        echo "built ${src}.qsb"
    done
' bash "${sources[@]}"
