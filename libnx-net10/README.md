# libnx-net10 — .NET 10.0.16 LTS libnx (Switch) port

Branch `libnx-net10` in this clone (`dotnet_runtime-net10`) = upstream `dotnet/runtime` **v10.0.16**
(`e90aefe1c`, release/10.0 LTS, 2026-12-08) + exelix11 `libnx` port + JohnUzoka `terrabuilder-nx`
runtime fixes + our fixes found while building/booting a hello NRO on NeXium.

Nothing here is pushed. Upstream `release/10.0` tip at the time was `77a1a81571` (2026-12-17).

## Commits (newest first)

| Commit | What |
| --- | --- |
| `1a8c66811` | fixes found by building and booting .NET 10 (sockets, minipal host/target split, mono.proj offsets/libclang, assembly.c `assemblies_path` fallback, ALC patch reverted) |
| `548fff7bc` | terrabuilder patches: coop managed-allocator critical region/LLVM barrier, AOT ALC resolve (reverted in `1a8c66811`), newlib strftime fix in `mono-log-libnx.c` |
| `45d9eb013` … `2372da25b` | 7 cherry-picked `JohnUzoka/dotnet_runtime` `terrabuilder-nx` commits (switch-table codeman, sockets DEBUG guard, fake-mmap absolute alignment, TLS NULL destructor, interp unwind ×2, POSIX rename/fchmod) — all applied cleanly |
| `4e8c5a8f5` | 3-way merge of exelix11 `libnx` (`289cdaa5`, base `c97d3a41`) onto `v10.0.16`; 18 conflict files resolved |

Diff vs `v10.0.16`: 103 files, +~2735/−244.

## Port deltas vs the .NET 9 `libnx` branch

- **offsets tool moved** upstream to `src/mono/mono/offsets/offsets-tool.py`; the two libnx hunks
  (`LIBNX_DEFINES`, `aarch64-none-elf` + `devkitA64` target) auto-merged there. The tool now imports
  `clang.cindex` from the restore-time `runtime.linux-x64.Microsoft.NETCore.Runtime.Mono.LLVM.Libclang`
  NuGet package (`PYTHONPATH=$(_LibclangPythonBindingsPath)`, `--libclang`, `--libclang-headers`).
- **`Directory.Build.props` split**: upstream moved host-OS / target-OS properties to
  `eng/OSArch.props` and `eng/RuntimeIdentifier.props`; libnx (`_hostOS=libnx`, `TargetsLibnx`,
  `TargetsUnix`) added there. `eng/build.sh` accepts `--os libnx`.
- **`mono.proj`**:
  - `_LibclangPackageReferencePathPropertyName` ItemGroup now also evaluates when
    `TargetsLibnx == true` (on libnx `MonoUseCrossTool` is set inside `BuildMonoCross`, so the static
    ItemGroup was skipped and `--libclang`/`PYTHONPATH` came out empty).
  - The offsets tool runs only when the offsets file is missing, `MonoGenerateOffsetsOSGroups` is set,
    or a sysroot is present: the host cross-compiler build has no `ROOTFS_DIR` (no target sysroot),
    and upstream .NET 10 no longer skips the tool when `offsets-aarch64-none-elf.h` already exists.
  - `TargetsLibnx`/`Platform == arm64` sets `MonoUseCrossTool=true`, `MonoAotAbi=aarch64-none-elf`,
    `MonoAotOffsetsPrefix=$(MonoCrossDir)/devkitA64/bin/aarch64-none-elf`,
    `MonoAotCMakeSysroot=$(MonoCrossDir)`; `BuildMonoAOTCrossCompiler` true when
    `BuildMonoAOTCrossCompilerOnly`; coop suspend; perf-tracing args; `TARGET_BUILD_ARCH=arm64`.
- **`src/mono/CMakeLists.txt`**: `AOT_TARGET_TRIPLE=aarch64-none-elf` → `TARGET_SYSTEM_NAME=libnx`;
  `CLR_CMAKE_HOST_OS=libnx` host branch (`HOST_LIBNX`, no symlinks, static, no perf tracing,
  `MONO_ARCH_DISABLE_HW_TRAPS=1`); `TARGET_LIBNX`; coop suspend; `EGLIB_SEARCHSEP=";"`.
- **`eng/common/cross/toolchain.cmake`**: libnx branch (devkitA64 `aarch64-none-elf`, `-DSWITCH`,
  `-march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE`, `-g -Wall -O2 -ffunction-sections`).
- **`System.Private.CoreLib.Shared.projitems`**: `UseMinimalGlobalizationData` also for libnx.
  `System.Private.CoreLib.csproj`: `SupportedPlatform=libnx`.
- **`System.Net.Sockets`**: libnx TFM compiles `SocketAsyncEngine.Libnx.cs` +
  `UnixDomainSocketEndPoint.Unix.cs` + `Interop.SocketEvent.cs`; `SR.net_sockets_handle_already_used`
  was removed upstream → literal message; `SocketAsyncContext.Unix.cs` unregisters via the libnx
  engine's handle-based instance method (`_asyncEngine!.UnregisterSocket(handle)`), upstream calls the
  static `SocketAsyncEngine.UnregisterSocket(this)` (libnx engine has no global-context table).
  `SocketAsyncEngine.Libnx.cs` has the Release `#if DEBUG` console guard (terrabuilder commit).
- **`minipal/thread.h` / `minipal/random.c`**: libnx paths only for `TARGET_LIBNX && __SWITCH__`.
  The host `mono-aot-cross` build for triple `aarch64-none-elf` defines `TARGET_LIBNX` without a
  Switch toolchain; minipal is compiled on the Linux host too. `threadGetCurHandle()` without
  `_Thread_local` caching (native TLS is limited); no `pthread_setname_np`.
- **`System.Native`**: `pal_networking.c` (DISABLE_IPV6, UDS sizes, InterfaceNameToIndex,
  CMSG_SPACE guards merged with upstream), `pal_threading.c` (`minipal_get_current_thread_id`),
  `pal_time.c`, `pal_io.c` (rename/fchmod fixes), `pal_process_libnx.c`, `pal_console_wasi.c`,
  `CMakeLists.txt` (wasi/libnx branches), `configure.cmake` (libnx next to wasi/browser).
- **`System.Security.Cryptography`, `System.Net.NameResolution`, `System.Console`,
  `System.IO.Compression`, `System.Net.Http/Primitives/Security`, `Microsoft.NETCore.Platforms`,
  `RuntimeMetrics.cs`, `Common.Tests.csproj`**: libnx TFMs/conditions kept alongside new upstream
  ones (`wasi`, `loongarch64`, `SYSTEM_SECURITY_CRYPTOGRAPHY`, `EnableLibraryImportGenerator`).
- **Mono runtime**: the 8 added libnx files (`mono-mmap-libnx.c`, `mono-log-libnx.c`,
  `mono-codeman-libnx.c/.h`, `mono-threads-libnx.c`, `SocketAsyncEngine.Libnx.cs`,
  `Environment.Libnx.cs`, `pal_process_libnx.c`) unchanged; TLS fake implementation, SGen, AOT,
  arm64 codegen, coop suspend patches all applied cleanly (auto-merged).
- **`assembly.c` (`TARGET_LIBNX`)**: `netcore_load_reference` probes `assemblies_path` for
  `<name>.dll` when the preload-hook result is NULL. In .NET 10 the CoreLib AOT module references
  `System.Runtime.Serialization.Formatters` and `System.Diagnostics.DiagnosticSource`; during
  `mono_init()` → corlib load hook → `load_aot_module` → `load_image` no preload hook is installed
  yet (mono-nx launchers call `mono_set_dirs()` only), and the later managed Resolving-event fallback
  deadlocked on the corlib image lock.
- **`eng/common/cross/toolchain.cmake`**: `-O2` override of Release's `-O3` kept as in the libnx port.

## Build recipe (verified 2026-12-21/22, Docker Desktop, 20 cores, 15 GB container)

Image (`libnx-net10/Dockerfile`): `stardewmapi-nx-toolchain:20260219-rel3` (devkitA64 20260219 + mono-nx
ICU libs at `/opt/mono-nx-sdk/icu/libnx`) + `clang-19 lld-19 libclang-19-dev llvm-19` (llvm-19 tools
symlinked as `llvm-ar` etc. in `/usr/local/bin` for CMake's clang toolchain lookup) + .NET SDK
**10.0.115** in `/usr/local/dotnet-10` (`DOTNET_ROOT`, PATH first).

Source: `git archive HEAD` from this clone → `/build/dotnet_runtime` (must be LF; do not bind-mount a
Windows CRLF checkout).

```sh
# 1) target runtime + CoreLib + native libs + sfx (framework DLLs, Mono.Linker/illink), Release (~15-20 min cold, shared with other builds)
ROOTFS_DIR=/opt/devkitpro ICU_NX_INSTALL_DIR=/opt/mono-nx-sdk/icu/libnx ./build.sh \
  -c Release --subset mono.runtime+mono.corelib+libs.native+libs.sfx --cross -a arm64 --os libnx

# 2) libnx AOT offsets header (7 s)
ROOTFS_DIR=/opt/devkitpro ./build.sh -c Release -s mono.aotcross /p:MonoGenerateOffsetsOSGroups=libnx

# 3) host x64 mono-aot-cross, non-LLVM (34 s)
ROOTFS_DIR= ./build.sh -c Release -s mono /p:AotHostArchitecture=x64 /p:AotHostOs=linux \
  /p:MonoCrossAOTTargetOS=libnx /p:SkipMonoCrossJitConfigure=true \
  /p:BuildMonoAOTCrossCompilerOnly=true /p:BuildMonoAOTCrossCompiler=true

# 4) LLVM-enabled host mono-aot-cross (30 s incremental; reuses the cross obj dir and replaces mono-aot-cross)
ROOTFS_DIR= ./build.sh -c Release -s mono /p:AotHostArchitecture=x64 /p:AotHostOs=linux \
  /p:MonoCrossAOTTargetOS=libnx /p:SkipMonoCrossJitConfigure=true \
  /p:BuildMonoAOTCrossCompilerOnly=true /p:BuildMonoAOTCrossCompiler=true \
  /p:MonoAOTEnableLLVM=true /p:Compiler=clang-19
```

Scripts: `build_target.sh` (step 1), `build_aot.sh {offsets|cross|llvm}` (steps 2-4),
`rebuild_runtime.sh` (subset `mono.runtime` only, ~6-15 s incremental), `gather_sdk.sh`
(rel-3-style SDK tree with net10.0/Release names), `hello_net10.sh` (hello smoke NRO).
`docker build` of the image took 43 s (layers cached).

## Artifacts (Release)

| Artifact | Path under `artifacts/` | Size |
| --- | --- | --- |
| Framework | `bin/runtime/net10.0-libnx-Release-arm64/` | 171 DLLs, 16,640,512 B |
| CoreLib | `bin/mono/libnx.arm64.Release/System.Private.CoreLib.dll` | 4,983,296 B |
| `libmonosgen-2.0.a` | `obj/mono/libnx.arm64.Release/out/lib/` | 50,941,294 B (Σ `.text` 2,378,884 B / 285 objs; rel-3 Debug 2,384,388 B / 277 objs) |
| Mono components | same dir | debugger-stub, diagnostics_tracing-stub, hot_reload-stub, marshal-ilgen-static |
| Native libs | `bin/native/net10.0-libnx-Release-arm64/` (also copied into runtime dir) | `libSystem.Native.a` 681,310; `libSystem.Globalization.Native.a` 626,098; `libSystem.IO.Compression.Native.a` 44,016; **plus new** `libbrotlienc.a` 8.6 MB, `libbrotlidec.a` 500 KB, `libbrotlicommon.a` 178 KB, `libz.a` 1.49 MB |
| zlib | `obj/mono/libnx.arm64.Release/_deps/fetchzlibng-build/libz.a` | 1,205,712 B |
| ILLink | `bin/Mono.Linker/Release/net10.0/illink.dll` | 748,544 B |
| ILLink XML | `src/mono/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.xml` (26.5 KB) | `src/libraries/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.Shared.xml`, `ILLink.LinkAttributes.Shared.xml` (4.8 KB) — **`ILLink.LinkAttributes.xml` no longer exists** |
| AOT offsets | `obj/mono/libnx.arm64.Release/cross/offsets-aarch64-none-elf.h` | 13,210 B |
| `mono-aot-cross` | `bin/mono/linux.x64.Release/cross/linux-x64/libnx-arm64/` | 3,619,472 B non-LLVM; LLVM build: 16,685,544 + `opt` 60,531,280 + `llc` 60,548,136 + `libc++.so.1` 1,401,400 + `libc++abi.so.1` 305,288 (+ `.dbg`) |
| SDK stage (`gather_sdk.sh`) | `/build/sdk` → `mono-nx-sdk-net10-linux-x64-release.tar.gz` | 368 MB → 127,659,627 B tar.gz, sha256 `b38c0abfaf1c79211c74188ccee32bc3ba4596a8c949c25c44c10c1257f24830` |

`mono-aot-cross --version`: `Mono JIT compiler version 10.0.16.0 (42.42.42.42424)`, `Architecture: arm64`,
`LLVM: supported, not enabled.` (non-LLVM) / `LLVM: yes(1900)` (LLVM build).

## Validation done

- **hello NRO (net10.0 app, ILLink → AOT → link) boots in NeXium 0.1.0**: NRO 56,337,892 B
  (ELF `.text` 22,213,975 B; 7 trimmed DLLs 1,900,032 B; 7 AOT modules), managed output:
  `Hello from StardewMAPI-nx Mono AOT!`, `HELLO_AOT_NX_MARKER`, `Are we on switch? True`,
  `Runtime: 10.0.16`, `Sum of squares 1..10 = 385`, `Terminating application`.
  (rel-3 .NET 9 Debug-BCL hello NRO was 61,464,708 B.)
- **GamePatcher `patch-bcl` applies cleanly to the .NET 10 Release `System.Private.Xml.dll`**:
  `Status: Applied, verified=True`, all writer/reader/perf IL edits matched (62 -> 60 at 2 sites,
  ResolveAddMethod ×2, GetExistingCollection/IsReadOnlyPropertyMember, member-lookup/ctor/Add/MemberMapping
  caches); output 3,104,256 B.
- **LLVM AOT works with the .NET 10 compiler**: `hello.dll` compiled with `--llvm` (`1320/1320`,
  opt+llc run, 4 s): `.text` 17,980 (main) + 385,768 (sidecar) = 403,748 B vs 727,372 B plain (−44.5 %).
- Not done: full Stardew/SMAPI AOT + NRO boot, real Switch hardware, interpreter/JIT, BCL IL patch
  applied *through* ILLink+AOT of a game module, monoaotcross offsets `--validate-outfile` diff.
