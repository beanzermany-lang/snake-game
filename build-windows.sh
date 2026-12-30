#!/usr/bin/env bash
# Build dist/snake.exe on Linux (no Windows SDK needed).
# Needs Blood 0.0.26 on PATH, plus: apt install clang lld llvm mingw-w64-x86-64-dev
set -euo pipefail
cd "$(dirname "$0")"

mingw=${MINGW_LIB:-/usr/x86_64-w64-mingw32/lib}
ar=$(command -v llvm-ar || command -v llvm-ar-18)
libs=$(mktemp -d)
trap 'rm -rf "$libs"' EXIT

# MinGW-w64 import libraries, under the names the MSVC linker asks for.
for name in kernel32 synchronization bcrypt ws2_32 ucrt; do
    cp "$mingw/lib$name.a" "$libs/$name.lib"
done
for name in msvcrt oldnames legacy_stdio_definitions; do
    "$ar" rcs "$libs/$name.lib"
done
clang --target=x86_64-pc-windows-msvc -O2 -ffreestanding -fms-extensions \
    -c windows/winstart.c -o "$libs/winstart.obj"
"$ar" rcs "$libs/vcruntime.lib" "$libs/winstart.obj"

# The icon: compile it, then have the linker pick it up through a clang wrapper.
rc=$(command -v llvm-rc || command -v llvm-rc-18)
(cd assets && "$rc" /fo "$libs/snake.res" snake.rc)
clang=$(command -v clang)
cat > "$libs/clang" <<WRAPPER
#!/bin/sh
for arg in "\$@"; do
    case "\$arg" in *.exe) exec "$clang" "\$@" "$libs/snake.res" ;; esac
done
exec "$clang" "\$@"
WRAPPER
chmod +x "$libs/clang"

mkdir -p dist
# BLOOD_CPU=x86-64 so the game also runs on CPUs without AVX2.
BLOOD_CPU=x86-64 BLOOD_CC="$libs/clang" LIB="$libs" \
    blood build --target windows-x64 -o dist/snake.exe
