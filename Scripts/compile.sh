#!/usr/bin/env bash
# Builds SDL as a static library with SDL's own CMake for one platform family into build/CSDL_<Family>/, following
# the shared-actions compile-script contract. Video, audio and input backends that SDL loads at run time
# (X11, Wayland, ALSA, PulseAudio on Linux) only need their headers here.
#   usage: compile.sh apple|linux|windows
set -euo pipefail
family="${1:?usage: compile.sh apple|linux|windows}"
bash Scripts/fetch-upstream.sh
case "$family" in apple) Family=Apple ;; linux) Family=Linux ;; windows) Family=Windows ;; *) echo "unknown family" >&2; exit 1 ;; esac
out="build/CSDL_${Family}"
rm -rf "$out"; mkdir -p "$out/include"
common=(-DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST_LIBRARY=OFF -DSDL_EXAMPLES=OFF -DSDL_TESTS=OFF -DSDL_INSTALL=OFF
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_POSITION_INDEPENDENT_CODE=ON)
jobs=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)

# build_one <triple folder> <cmake arguments...>: configures, builds and copies libSDL3 into the triple folder.
build_one() {
  local triple="$1"; shift
  local dir=".upstream/build/$triple"
  cmake -S .upstream/src -B "$dir" "${common[@]}" "$@" >/dev/null
  cmake --build "$dir" --config Release --parallel "$jobs" >/dev/null
  mkdir -p "$out/$triple"
  local lib
  lib=$(find "$dir" -maxdepth 2 \( -name 'libSDL3.a' -o -name 'SDL3-static.lib' -o -name 'SDL3.lib' \) | head -1)
  [ -n "$lib" ] || { echo "no static SDL library built for $triple" >&2; exit 1; }
  cp "$lib" "$out/$triple/"
  echo "built $triple"
}

case "$family" in
  apple)
    build_one arm64-apple-macosx -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0
    build_one arm64-apple-ios -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=18.0
    build_one arm64-apple-ios-simulator -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphonesimulator -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=18.0
    build_one arm64-apple-tvos -DCMAKE_SYSTEM_NAME=tvOS -DCMAKE_OSX_SYSROOT=appletvos -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=26.0
    build_one arm64-apple-tvos-simulator -DCMAKE_SYSTEM_NAME=tvOS -DCMAKE_OSX_SYSROOT=appletvsimulator -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=26.0
    build_one arm64-apple-xros -DCMAKE_SYSTEM_NAME=visionOS -DCMAKE_OSX_SYSROOT=xros -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=26.0
    build_one arm64-apple-xros-simulator -DCMAKE_SYSTEM_NAME=visionOS -DCMAKE_OSX_SYSROOT=xrsimulator -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=26.0
    ;;
  linux)
    if command -v apt-get >/dev/null && [ -n "${CI:-}" ]; then
      sudo apt-get update -q >/dev/null
      # The build dependencies listed in SDL's README-linux for Ubuntu (headers of the backends SDL loads at run time).
      sudo apt-get install -y -q pkg-config libasound2-dev libpulse-dev libaudio-dev libfribidi-dev libjack-dev libsndio-dev \
        libx11-dev libxext-dev libxrandr-dev libxcursor-dev libxfixes-dev libxi-dev libxss-dev libxtst-dev libxkbcommon-dev \
        libdrm-dev libgbm-dev libgl1-mesa-dev libgles2-mesa-dev libegl1-mesa-dev libdbus-1-dev libibus-1.0-dev libudev-dev \
        libthai-dev libpipewire-0.3-dev libwayland-dev libdecor-0-dev liburing-dev >/dev/null
    fi
    build_one x86_64-unknown-linux-gnu -DCMAKE_C_COMPILER=clang
    ;;
  windows)
    build_one x86_64-unknown-windows-msvc -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL
    ;;
esac
# Headers from the configured tree (SDL_build_config is internal; the public headers are in include/SDL3).
cp -R .upstream/src/include/SDL3 "$out/include/"
cp csrc/include/* "$out/include/"
rm -rf .upstream/build
echo "compiled $out"
