#!/usr/bin/env bash
# builds .qsb files in a throwaway container, for machines without the Qt qsb tool
set -euo pipefail

engine="$(command -v docker || command -v podman || true)"
if [ -z "$engine" ]; then
    echo "docker or podman is needed" >&2
    exit 1
fi

scripts="$(cd "$(dirname "$0")" && pwd)"
image="abyss-qsb:$(sha256sum "$scripts/Containerfile.qsb" | cut -c1-12)"

if ! "$engine" image inspect "$image" > /dev/null 2>&1; then
    echo "building $image once, this downloads packages"
    "$engine" build -t "$image" -f "$scripts/Containerfile.qsb" "$scripts"
fi

cd "$scripts/../quickshell/shaders"

if [ "$#" -gt 0 ]; then
    sources=("$@")
else
    sources=(*.frag)
fi

userns=()
case "$engine" in
    *podman) userns=(--userns=keep-id) ;;
esac

"$engine" run --rm --pull=never --network none --cap-drop ALL \
    --security-opt no-new-privileges "${userns[@]}" \
    --user "$(id -u):$(id -g)" -v "$PWD":/work -w /work "$image" bash -c '
    set -e
    for src in "$@"; do
        /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o "${src}.qsb" "$src"
        echo "built ${src}.qsb"
    done
' bash "${sources[@]}"
