#!/bin/bash
# Step 3: generate libnx AOT offsets header (Switch toolchain config.h via offsets-tool.py).
# Step 4: build the host (linux-x64) mono-aot-cross for libnx, Release, no LLVM.
# Step 5: build the host mono-aot-cross with LLVM (MonoAOTEnableLLVM=true, clang-19).
set -euo pipefail
cd /build/dotnet_runtime
export NUGET_PACKAGES=/build/nuget-packages
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export CMAKE_BUILD_PARALLEL_LEVEL=${CMAKE_BUILD_PARALLEL_LEVEL:-4}
phase=${1:-offsets}
start=$(date +%s)
case "$phase" in
  offsets)
    export ROOTFS_DIR=/opt/devkitpro
    export ICU_NX_INSTALL_DIR=/opt/mono-nx-sdk/icu/libnx
    ./build.sh -c Release -s mono.aotcross /p:MonoGenerateOffsetsOSGroups=libnx
    ;;
  cross)
    unset ROOTFS_DIR || true
    export ROOTFS_DIR=
    ./build.sh -c Release -s mono /p:AotHostArchitecture=x64 /p:AotHostOs=linux /p:MonoCrossAOTTargetOS=libnx \
      /p:SkipMonoCrossJitConfigure=true /p:BuildMonoAOTCrossCompilerOnly=true /p:BuildMonoAOTCrossCompiler=true
    ;;
  llvm)
    unset ROOTFS_DIR || true
    export ROOTFS_DIR=
    ./build.sh -c Release -s mono /p:AotHostArchitecture=x64 /p:AotHostOs=linux /p:MonoCrossAOTTargetOS=libnx \
      /p:SkipMonoCrossJitConfigure=true /p:BuildMonoAOTCrossCompilerOnly=true /p:BuildMonoAOTCrossCompiler=true \
      /p:MonoAOTEnableLLVM=true /p:Compiler=clang-19
    ;;
  *) echo "unknown phase $phase" >&2; exit 2 ;;
esac
rc=$?
echo "PHASE_${phase}_RC=$rc elapsed=$(( $(date +%s) - start ))s $(date -u +%FT%TZ)"
exit $rc
