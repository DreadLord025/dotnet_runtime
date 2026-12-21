#!/bin/bash
# Stage a rel-3-style mono-nx SDK tree from the .NET 10 libnx Release build.
set -euo pipefail
RT=/build/dotnet_runtime
SDK=/build/sdk
CFG=Release
TFM=net10.0
A=$RT/artifacts
rm -rf "$SDK"; mkdir -p "$SDK"
cp -a /opt/mono-nx-sdk/icu "$SDK/icu"

D="$SDK/dotnet_runtime/artifacts"
# Mono runtime dir: include + CoreLib dll
mkdir -p "$D/bin/mono/libnx.arm64.$CFG/include"
cp -a "$A/bin/mono/libnx.arm64.$CFG/include/mono-2.0" "$D/bin/mono/libnx.arm64.$CFG/include/"
cp "$A/bin/mono/libnx.arm64.$CFG"/*.dll "$D/bin/mono/libnx.arm64.$CFG/"
# Framework DLLs
mkdir -p "$D/bin/runtime/$TFM-libnx-$CFG-arm64"
cp "$A/bin/runtime/$TFM-libnx-$CFG-arm64"/*.dll "$D/bin/runtime/$TFM-libnx-$CFG-arm64/"
# ILLink (Mono.Linker)
mkdir -p "$D/bin/Mono.Linker/$CFG/$TFM"
cp -a "$A/bin/Mono.Linker/$CFG/$TFM/." "$D/bin/Mono.Linker/$CFG/$TFM/"
# Cross AOT compiler
mkdir -p "$D/bin/mono/linux.x64.$CFG/cross/linux-x64/libnx-arm64"
cp -a "$A/bin/mono/linux.x64.$CFG/cross/linux-x64/libnx-arm64/." "$D/bin/mono/linux.x64.$CFG/cross/linux-x64/libnx-arm64/" 2>/dev/null || true
# native static libs
mkdir -p "$D/bin/native/$TFM-libnx-$CFG-arm64"
cp "$A/bin/native/$TFM-libnx-$CFG-arm64"/*.a "$D/bin/native/$TFM-libnx-$CFG-arm64/"
# mono static libs + zlib
mkdir -p "$D/obj/mono/libnx.arm64.$CFG/out/lib" "$D/obj/mono/libnx.arm64.$CFG/_deps/fetchzlibng-build"
cp "$A/obj/mono/libnx.arm64.$CFG/out/lib"/*.a "$D/obj/mono/libnx.arm64.$CFG/out/lib/"
cp "$A/obj/mono/libnx.arm64.$CFG/_deps/fetchzlibng-build/libz.a" "$D/obj/mono/libnx.arm64.$CFG/_deps/fetchzlibng-build/" 2>/dev/null || cp "$A/bin/native/$TFM-libnx-$CFG-arm64/libz.a" "$D/obj/mono/libnx.arm64.$CFG/_deps/fetchzlibng-build/libz.a"
# ILLink xml
mkdir -p "$D/../src/mono/System.Private.CoreLib/src/ILLink"
cp "$RT/src/mono/System.Private.CoreLib/src/ILLink/"*.xml "$D/../src/mono/System.Private.CoreLib/src/ILLink/"
chmod +x "$D/bin/mono/linux.x64.$CFG/cross/linux-x64/libnx-arm64/mono-aot-cross" 2>/dev/null || true
echo "staged SDK: $(du -sh "$SDK" | cut -f1)"
ls "$D/bin/runtime/$TFM-libnx-$CFG-arm64" | wc -l
