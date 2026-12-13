#!/usr/bin/env bash
set -euo pipefail
umask 077
root=$(cd -- "$(dirname -- "$0")" && pwd -P)
out="$root/runtime"
if [[ -e "$out" || -L "$out" ]]; then
    echo "Move the previous runtime directory aside first." >&2
    exit 2
fi
need_file() { [[ -s "$1" && -f "$1" ]] || { echo "Missing file $1" >&2; exit 2; }; }
start_build() {
    command -v git >/dev/null
    docker info >/dev/null
    work=$(mktemp -d /tmp/frame-build.XXXXXXXX)
    echo "Working in $work. You can remove this directory after the build."
    python3 "$root/prepare-source.py" "$work/source"
    cd "$work/source"
    export JOBS="${JOBS:-2}"
}
host=
games=()
images=()
while (($#)); do
    case $1 in
        --lcs|--vcs)
            need_file "${2:?missing disc path}"
            games+=("${1#--}")
            images+=("$(realpath "$2")")
            ;;
        --host) host=${2:?missing SSH host} ;;
        *) echo "Use --host SSH_HOST and --lcs IMAGE and/or --vcs IMAGE" >&2; exit 2 ;;
    esac
    shift 2
done
[[ $host && $host != -* && ${#games[@]} -gt 0 ]] || { echo "Specify --host SSH_HOST and at least one disc" >&2; exit 2; }
start_build
export STEAM_FRAME_SYSROOT="$work/sysroot" OPENXR="$work/openxr" IMAGE=gta-stories-frame
docker build -t "$IMAGE" tools/steam_frame
bash tools/steam_frame/sysroot.sh "$host" "$STEAM_FRAME_SYSROOT"
bash tools/steam_frame/openxr.sh "$OPENXR"
binaries=()
for i in "${!games[@]}"; do
    game=${games[$i]}
    docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -e CC=clang-20 -e CXX=clang++-20 \
        -v "$PWD:$PWD" -w "$PWD" -v "${images[$i]}:/disc.iso:ro" "$IMAGE" \
        python3 tools/recompile.py --game "$game" /disc.iso
    bash tools/steam_frame/build.sh "$game" lto "$work/build-$game"
    binaries+=("$work/build-$game/game/$game")
done
bash tools/steam_frame/package.sh "$OPENXR" "$work/output" "${binaries[@]}"
cp -R "$work/output" "$out"
echo "Copy $out and the installer to the headset. Keep the runtime private."
