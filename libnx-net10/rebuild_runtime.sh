#!/bin/bash
# Rebuild only the libnx target runtime (libmonosgen-2.0.a + components) after a runtime source change.
set -euo pipefail
cd /build/dotnet_runtime
export ROOTFS_DIR=/opt/devkitpro
export ICU_NX_INSTALL_DIR=/opt/mono-nx-sdk/icu/libnx
export NUGET_PACKAGES=/build/nuget-packages
export CMAKE_BUILD_PARALLEL_LEVEL=${CMAKE_BUILD_PARALLEL_LEVEL:-4}
start=$(date +%s)
./build.sh -c Release --subset mono.runtime --cross -a arm64 --os libnx "$@"
echo "RUNTIME_RC=$? elapsed=$(( $(date +%s) - start ))s"
