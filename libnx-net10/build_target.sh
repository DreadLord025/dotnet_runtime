#!/bin/bash
# Step 1: .NET 10 libnx target build - runtime + CoreLib + native libs + sfx (framework/ILLink), Release.
set -euo pipefail
cd /build/dotnet_runtime
export ROOTFS_DIR=/opt/devkitpro
export ICU_NX_INSTALL_DIR=/opt/mono-nx-sdk/icu/libnx
export NUGET_PACKAGES=/build/nuget-packages
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export CMAKE_BUILD_PARALLEL_LEVEL=${CMAKE_BUILD_PARALLEL_LEVEL:-4}
start=$(date +%s)
echo "START $(date -u +%FT%TZ)"
./build.sh -c Release --subset mono.runtime+mono.corelib+libs.native+libs.sfx --cross -a arm64 --os libnx "$@"
rc=$?
echo "STEP1_RC=$rc elapsed=$(( $(date +%s) - start ))s $(date -u +%FT%TZ)"
exit $rc
