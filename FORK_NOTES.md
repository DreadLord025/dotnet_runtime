# dotnet_runtime — DreadLord025 fork notes (`.NET 10 LTS` default line)

> **Fork of [exelix11/dotnet_runtime](https://github.com/exelix11/dotnet_runtime)**, which is itself a fork of
> [dotnet/runtime](https://github.com/dotnet/runtime). The default `libnx` branch is now the **.NET 10 LTS** line:
> exelix11's libnx port of the Mono runtime, CoreLib/BCL and native PAL rebased onto upstream `dotnet/runtime`
> **`v10.0.16`** (release/10.0, supported to Nov 2028), with runtime/build fixes and the `libnx-net10/` build recipe.
> **All credit for the original port belongs to exelix11.** This fork keeps the upstream history and adds the fork
> notes below on the default `libnx` branch; `libnx-net10` is kept as an identical alias of the same commit.
> The old .NET 9.0.23 maintenance branch `libnx-v9.0.23` (tag `sdk-release-v9023`) is **retired** — branch deleted and
> the matching `sdk-release-v9023` release removed on 2026-12-22 (source preserved at tag `sdk-release-v9023`,
> `4ccf7cb0d`). Two active branch names total: `libnx` (default) and `libnx-net10` (alias).

This file lives on the default **`libnx`** branch: the tree is `libnx-net10` @ `3d5179750` (annotated tag
`sdk-release-net10`, the .NET 10 LTS source snapshot) plus this updated `README.md` / `FORK_NOTES.md` (docs only on
top of the tagged source). The history below is kept as the record of the port and of the retired .NET 9 line.

**Related repositories**

- [`DreadLord025/mono-nx`](https://github.com/DreadLord025/mono-nx) — fork of
  [exelix11/mono-nx](https://github.com/exelix11/mono-nx): launcher, SDK packaging and build scripts
  (`CONFIGURATION=Debug|Release`, `LLVM=1`, `patches/runtime/0001..0004`); it hosts the prebuilt .NET 10 LTS Release +
  LLVM SDK release [`sdk-release-net10`](https://github.com/DreadLord025/mono-nx/releases/tag/sdk-release-net10)
  (built from `libnx-net10`). Its `gather_sdk.sh` auto-detects `net10.0` and now packs the shared ILLink XMLs into
  net10 archives; `notes/build.md` documents the .NET 10 build flow (the old `sdk-release-v9023` .NET 9 release was
  retired and removed).
- [`DreadLord025/StardewMAPI-nx`](https://github.com/DreadLord025/StardewMAPI-nx) — downstream consumer (offline
  Mono/LLVM AOT baker and launcher); see its `docs/FORKS.md`, `docs/research/dotnet10-status.md` (.NET 10 status and
  full-game Docker build), `docs/research/mono-dotnet10-port.md` (.NET 10 port report) and
  `docs/research/mono-sdk-release.md` (retired v9.0.23 SDK build + validation report).

---

## Branch map

| Branch / tag | Base | State | Contents |
| --- | --- | --- | --- |
| **`libnx`** (default) | `libnx-net10` @ `3d5179750` + fork docs commit | **current default** | **.NET 10 LTS line.** Identical runtime/build tree to `libnx-net10` @ `3d5179750` (annotated tag `sdk-release-net10`); only the updated fork `README.md` / `FORK_NOTES.md` are added on top. |
| **`libnx-net10`** | `libnx` port merged onto upstream `dotnet/runtime` **`v10.0.16`** (`e90aefe1c`, release/10.0 LTS) | **current (alias)** | Points at the same commit as `libnx`. **.NET 10 LTS base.** 11 commits ahead of `v10.0.16`; diff vs `v10.0.16`: 110 files, +3,157 / −247 (103 code/props + 7 recipe files in `libnx-net10/`). Commits: `4e8c5a8f5` 3-way merge of the `libnx` port (`289cdaa5`, base `c97d3a41`) onto `v10.0.16` (18 conflict files resolved); `45d9eb013`..`2372da25b` 7 terrabuilder-nx fixes cherry-picked; `548fff7bc` coop managed allocator + LLVM `dmb ishst` + newlib `strftime`; `1a8c66811` .NET 10 build/boot fixes (sockets API, minipal host/target, `mono.proj` libclang + offsets re-run, `assembly.c` `assemblies_path` fallback; `mono-aot-alc-resolve` reverted); `3d5179750` `libnx-net10/` build recipe + README. Annotated tag `sdk-release-net10`. |
| `sdk-release-net10` (annotated tag) | tag → `3d5179750` | **current** | Source snapshot of the .NET 10 mono-nx SDK (tag object `1e82b91c9…`). |
| `v10.0.16` (tag) | upstream `dotnet/runtime` `e90aefe1c` | pushed for provenance | Upstream .NET 10 LTS release tag (2026-12-08) used as the rebase base. |
| `libnx-v9.0.23` @ `4ccf7cb0d` | old 9.0.3-era `libnx` + upstream `v9.0.23` + runtime fixes | **retired — branch deleted (2026-12-22)** | Old **Release + .NET 9.0.23 servicing base** (out of support since 2026-11-10). Merge of upstream `dotnet/runtime` `v9.0.23` (2026-11-10, conflict-free, merge commit `ff4638a6f`) + 7 runtime fixes cherry-picked from JohnUzoka/terrabuilder-nx (`1db9a29f0`..`6ff6f7d04`) + 3 patches (`1209e9536` newlib `strftime`, `e840c0eba` cooperative-suspend managed allocator / LLVM store-store barrier, `4ccf7cb0d` AOT module reference resolution in the loading ALC). Diff vs `v9.0.23`: 101 files, +2,730 / −243. Source preserved at tag `sdk-release-v9023`; the matching mono-nx `sdk-release-v9023` SDK release was removed. |
| `sdk-release-v9023` (annotated tag) | tag → `4ccf7cb0d` | retired (tag kept for provenance) | Historical source snapshot of the .NET 9 mono-nx Release + LLVM SDK. The SDK release/asset itself was removed from `DreadLord025/mono-nx`. |
| `v9.0.23` (tag) | upstream `dotnet/runtime` `9d2830390` | pushed for provenance | Upstream .NET 9 servicing tag used as the old merge base. |
| `libnx-net10` build recipe | inside the branch (`libnx-net10/`) | current with the branch | `Dockerfile`, `build_target.sh`, `build_aot.sh`, `gather_sdk.sh`, `rebuild_runtime.sh`, `hello_net10.sh`, `README.md` (note: the branch name and this directory share the name; in git commands use `refs/heads/libnx-net10` or `--` if ambiguous — the default `libnx` branch points at the same tree). |

No `.NET 11` port exists in `exelix11/dotnet_runtime` or this fork (its `main` is frozen at 2025-05-17 and the `v10.*`
refs are inherited upstream refs); .NET 11 is not planned.

---

## What the `libnx` port is

> This section describes the inherited 9.0.3-era port from `exelix11/dotnet_runtime` `libnx` @ `289cdaa5`. The
> current default `libnx` branch carries that same port merged onto upstream **.NET 10 `v10.0.16`** (paths are
> `net10.0-libnx-<Configuration>-arm64` / `Mono.Linker/<Configuration>/net10.0`, recipe in `libnx-net10/`; see
> section 5 for the .NET 10 specifics).

**Target setup** (`eng/common/cross/toolchain.cmake`, `eng/native/configureplatform.cmake`,
`eng/native/configurecompiler.cmake`, `Directory.Build.props`, `src/mono/mono.proj`, `src/mono/CMakeLists.txt`):

- `CMAKE_SYSTEM_NAME=Libnx`, toolchain `aarch64-none-elf` (devkitA64), `CLR_CMAKE_TARGET_OS=libnx`,
  `CLR_CMAKE_HOST_OS=libnx` when cross-compiling, static libraries only (`DISABLE_SHARED_LIBS`), PIE.
- Compile flags: `-march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE`,
  `-g -Wall -O2 -ffunction-sections` (note: `-O2` is appended after CMake's per-configuration flags, so the
  runtime objects are `-O2` in both Debug and Release builds).
- Mono: `HOST_LIBNX` / `TARGET_LIBNX`, cooperative suspend (`ENABLE_COOP_SUSPEND`),
  `MONO_ARCH_DISABLE_HW_TRAPS=1`, AOT target triple `aarch64-none-elf` mapped to `TARGET_SYSTEM_NAME=libnx`,
  `EGLIB_SEARCHSEP=";"`, `MonoAotAbi=aarch64-none-elf`; host `mono-aot-cross` is built for `linux-x64` targeting
  `libnx-arm64`.
- newlib has no `mmap`, `dlopen`, `epoll`, signal handling or full pthreads, and Horizon does not allow RWX
  mappings; the port works around each of these (below).

**Added files (8)**

| File | Purpose |
| --- | --- |
| `src/mono/mono/utils/mono-mmap-libnx.c` | Fake `mmap` for Mono: one contiguous arena obtained from the launcher (`mono_nx_fakemmap_init(start, end)`), 64 KB pages, page table carved from the end of the arena; replaces the Windows `mwpm` allocator. Backs `mono_valloc`/`mono_vfree`, including SGen's nursery/LOS. |
| `src/mono/mono/utils/mono-log-libnx.c` | Syslog replacement: writes log lines to `./mono.log` (`logFileName = ".//mono.log"`, cwd-relative). |
| `src/mono/mono/utils/mono-codeman-libnx.c/.h` | Code memory via libnx `jitCreate`-style RW/RX aliases for AOT trampolines and method tables (no RWX pages). |
| `src/mono/mono/utils/mono-threads-libnx.c` | libnx thread helpers for the Mono thread layer. |
| `src/libraries/System.Net.Sockets/src/System/Net/Sockets/SocketAsyncEngine.Libnx.cs` | Socket async engine on libnx BSD sockets (continuations dispatched to the ThreadPool). |
| `src/libraries/System.Private.CoreLib/src/System/Environment.Libnx.cs` | Hooks `Environment.Exit` to `mono_nx_exit` in the launcher. |
| `src/native/libs/System.Native/pal_process_libnx.c` | Process PAL shim for libnx. |

**Modified areas (89 files in the port, ~+2.5k/−240 lines)**: build glue (`toolchain.cmake`,
`configureplatform.cmake`, `configurecompiler.cmake`, `Directory.Build.props`, `mono.proj`, `monoaotcross.proj`,
`src/mono/CMakeLists.txt`, `src/mono/mono/mini/CMakeLists.txt`, `src/mono/mono/utils/CMakeLists.txt`,
`src/native/libs/CMakeLists.txt`, `System.Native/CMakeLists.txt`, csproj/props for the libraries below); System.Native
PAL shims (`pal_io.c`, `pal_networking.c`, `pal_time.c`, `pal_runtimeinformation.c`, `pal_threading.c`,
`pal_memory.c`, `pal_console.c`, `minipal/random.c`); `Path.Unix.cs` / `PathInternal.Unix.cs` (newlib/`sdmc:`
paths); CoreLib projitems; `System.Console`, `System.Net.Sockets`/`NameResolution`/`Http`/`Security`,
`System.Security.Cryptography`, `System.IO.Compression` projects; test project tweaks and the xunit runner
(`managed/test_runner` in mono-nx).

**Build outputs** (net9.0; shown for Debug, Release uses `...Release...` paths):

| Output | Path |
| --- | --- |
| `System.Private.CoreLib.dll` + Mono headers | `artifacts/bin/mono/libnx.arm64.Debug/` |
| Framework DLLs (BCL) | `artifacts/bin/runtime/net9.0-libnx-Debug-arm64/` |
| Native static libs (`libSystem.Native.a`, ...) | `artifacts/bin/native/net9.0-libnx-Debug-arm64/` |
| `libmonosgen-2.0.a`, mono components, zlib | `artifacts/obj/mono/libnx.arm64.Debug/out/lib/` and `.../_deps/fetchzlibng-build/` |
| ILLink | `artifacts/bin/Mono.Linker/Debug/net9.0/` |
| Host AOT cross-compiler | `artifacts/bin/mono/linux.x64.Debug/cross/linux-x64/libnx-arm64/mono-aot-cross` |

**Build commands** — for the current `.NET 10 LTS` line use the `libnx-net10/` recipe inside the branch (see
section 5) or `DreadLord025/mono-nx` `build_mono.sh` + `gather_sdk.sh` with the .NET 10 SDK. The legacy 9-era command
sequence from the old `mono-nx` Docker image, from the `dotnet_runtime` checkout inside that container:

```sh
export ROOTFS_DIR=$DEVKITPRO
./build.sh -c Debug --subset mono.runtime+mono.corelib+libs.native+libs.sfx --cross -a arm64 --os libnx
./build.sh -c Debug -s mono.aotcross /p:MonoGenerateOffsetsOSGroups=libnx
ROOTFS_DIR= ./build.sh -c Debug -s mono /p:AotHostArchitecture=x64 /p:AotHostOS=linux \
  /p:MonoCrossAOTTargetOS=libnx /p:SkipMonoCrossJitConfigure=true \
  /p:BuildMonoAOTCrossCompilerOnly=true /p:BuildMonoAOTCrossCompiler=true
```

---

## Fork work on `libnx-v9.0.23` (retired legacy .NET 9 line, tag `sdk-release-v9023`)

> **Retired (2026-12-22).** The `libnx-v9.0.23` branch was deleted, the `sdk-release-v9023` release/tag was removed
> from `DreadLord025/mono-nx`, and the source is kept only as tag `sdk-release-v9023` (`4ccf7cb0d`) for provenance.
> The sections below are the historical record of that work.

### 1. Release builds (`CONFIGURATION=Release`)

- Build with `./build.sh -c Release ...` (or `mono-nx` `build_mono.sh` with `CONFIGURATION=Release`). `mono.proj`
  passes `-DCMAKE_BUILD_TYPE=Release` and `-DNDEBUG`; Debug passes `-D_DEBUG` and enables `ENABLE_CHECKED_BUILD` +
  `ENABLE_CHECKED_BUILD_PRIVATE_TYPES` (checked-build hooks in threads/GC/metadata). `_MonoMinimal` is only applied
  to WASM/WASI, so a libnx Release runtime keeps debugger, logging and assert messages.
- **Native runtime**: objects are already `-O2` in Debug (see toolchain flags above). Measured Release vs rel-3
  Debug (`libmonosgen-2.0.a`, 277 objects): `.text` 2,384,388 → 2,358,712 B (−1.08 %), `.rodata` −5.7 %,
  `checked_build_init` symbol absent (`ENABLE_CHECKED_BUILD` dropped), archive +1.9 % (debug info).
- **Managed BCL/framework** (measured): 168 framework DLLs 18,624,512 → 15,199,744 B (**−18.39 %**);
  `System.Private.Xml.dll` −22.4 %, `System.Text.Json.dll` −26.2 %, `System.Text.RegularExpressions.dll` −26.4 %,
  `System.Private.CoreLib.dll` 5,572,096 → 4,788,224 B (−14.1 %; rel-3 shipped a Debug-IL CoreLib),
  `illink.dll` −9.5 %.
- **Hello-world AOT + link + NeXium boot** with the Release SDK vs rel-3: trimmed DLLs −19.3 %, AOT objects −21.0 %,
  ELF `.text` −13.3 %, ELF `.rodata` −34.8 %, **NRO 61,465,060 → 55,476,196 B (−9.74 %)**; runtime reports `9.0.23`.
- Release status: **validated** by the `sdk-release-v9023` build, hello/NeXium/stage_aot checks and the downstream
  full-game Stardew Valley + SMAPI build on real Switch V2 (see the `sdk-release-v9023` section below).

### 2. Runtime fixes from JohnUzoka / terrabuilder-nx (`JohnUzoka/dotnet_runtime` branch `terrabuilder-nx`)

Seven universal fixes on top of `libnx` `289cdaa5`, cherry-picked with `-x` (author credit preserved) and applied
over the v9.0.23 merge with 0 conflicts. `mono-nx` `patches/runtime/0001..0004` are copies of the ones that also apply
to a plain `libnx` checkout (0001 = the Release sockets guard).

| Fix (commit on `libnx-v9.0.23`) | File | Why |
| --- | --- | --- |
| `1db9a29f0` skip codeman write aliasing for AOT-only switch tables | `mono/mini/mini-runtime.c` | AOT-only switch tables are data (`mono_mem_manager_alloc`), not code; calling `mono_codeman_enable_write_ex` on them aborts on Horizon. |
| `26cf05075` guard `Console.WriteLine` in the socket engine with `#if DEBUG` | `SocketAsyncEngine.Libnx.cs` | `System.Net.Sockets` only references `System.Console` in Debug; without the guard a Release build fails. |
| `b250f87df` align fake `mmap` allocations to absolute addresses | `mono-mmap-libnx.c` | SGen aligns its 16 MB nursery with `mono_valloc_aligned`; aligning page indices instead of absolute addresses broke that guarantee (heap start is only 4 MB aligned in mono-nx `heap.c`). |
| `cf48e4ceb` emulated TLS follows POSIX NULL-value destructor semantics | `mono-tls.c` | Setting a TLS value to `NULL` must clear the destructor bitmap bit; destructor iteration matches POSIX behaviour. Complements exelix's `289cdaa5d`. |
| `0b8c4b1ee`, `86a279583` interpreter unwind fixes | `mono/mini/interp/interp.c` | Restore `stack_pointer` and pop the data stack when unwinding into compiled code; unwind correctly across nested compiled/interpreter boundaries. |
| `6ff6f7d04` POSIX `rename()` overwrite semantics + ignore `fchmod` `ENOSYS` in `CopyFile` | `src/native/libs/System.Native/pal_io.c` | Horizon `rename()` returns `EEXIST` when the destination exists; `SystemNative_Rename` falls back to copy/temp+rename and rejects directories. Relevant for atomic file replacement (e.g. save rotation) and `File.Copy` on SD. |

### 3. Our fixes (3 extra commits)

| Fix (commit) | File | Why |
| --- | --- | --- |
| `1209e9536` numeric `strftime` format (`%Y-%m-%d %H:%M:%S`, epoch fallback) | `mono/mono/utils/mono-log-libnx.c` | newlib's `strftime` has no `%F`/`%T`, so the old format printed literal `%F %T` in `mono.log`. Also `patches/runtime/0002-mono-log-libnx-strftime-portable.patch` in `DreadLord025/mono-nx`. |
| `e840c0eba` cooperative-suspend managed allocator + LLVM store-store barrier | `mono/metadata/sgen-client-mono.h`, `mono/mini/mini-llvm.c` | Ported from terrabuilder's `mono-coop-managed-allocator.patch`: disable `MANAGED_ALLOCATOR_CAN_USE_CRITICAL_REGION` under `ENABLE_COOP_SUSPEND` (a running thread is never interrupted; the allocator fast path has no safepoint), and emit `dmb ishst` for the managed-allocator release barrier in the LLVM backend instead of a full fence. |
| `4ccf7cb0d` AOT module assembly references resolve in the loading ALC | `mono/mini/aot-runtime.c` | Ported from terrabuilder's `mono-aot-alc-resolve.patch`: resolve `load_image` references in `mono_assembly_get_alc(amodule->assembly)` with `requesting_assembly` set instead of the ambient ALC; AOT-only mode otherwise aborts for modules in a custom ALC that reference assemblies only that ALC provides. |

### 4. .NET 9 servicing (`v9.0.23`)

- `v9.0.23` (2026-11-10) is the final .NET 9 release; .NET 9 is out of support since 2026-11-10. The upstream delta
  merged into `libnx-v9.0.23` is 631 files changed (+37,842 / −6,705); `src/mono` 84 files, `src/libraries` 313 files,
  `src/native` 37 files.
- Rebase result: **0 conflicts**; post-merge port diff vs `v9.0.23` is still the 97 port files (8 added, 89 modified),
  all 8 libnx-added files byte-identical to `289cdaa5d`, every added/removed line of the original port diff preserved
  (checked programmatically). `global.json` now pins .NET SDK **9.0.121** (install 9.0.121 or newer in the build image).
- After the 7 cherry-picks + 3 patches, the branch diff vs `v9.0.23` is **101 files, +2,730 / −243** (the 4 extra files
  are `interp.c`, `aot-runtime.c`, `sgen-client-mono.h`, `mini-llvm.c`).
- Built and validated: the Release SDK reports `Runtime: 9.0.23` (rel-3: `9.0.3`), `mono-aot-cross` reports
  `Mono JIT compiler version 9.0.23.0`.

### 5. .NET 10 LTS (current default line, `libnx` / `libnx-net10`) and .NET 11

- **Base:** upstream `dotnet/runtime` **`v10.0.16`** (`e90aefe1c`, 2026-12-08, release/10.0 LTS); upstream `release/10.0`
  branch tip was `77a1a81571` (34 commits further). `global.json` pins .NET SDK 10.0.115, Arcade
  10.0.0-beta.26561.107, Mono LLVM pin 19.1.0-alpha.1.25461.1. This is the first .NET 10 libnx branch known to us
  (exelix11 `libnx` is 9.0.3-era, JohnUzoka `terrabuilder-nx` is still `289cdaa5` + 7 fixes).
- **Rebase:** `4e8c5a8f5` merges the 9.0.3-era `libnx` port (`289cdaa5`, base `c97d3a41`) onto `v10.0.16`. The 18
  predicted conflict files were all build glue/shims (`Directory.Build.props` split into `OSArch.props`/`RuntimeIdentifier.props`,
  `toolchain.cmake`, `configureplatform.cmake`, `Microsoft.NETCore.App.Runtime.*.sfxproj`, sockets/NameResolution/Crypto
  csproj, `RuntimeMetrics.cs`, `CoreLib.Shared.projitems`, `mono.proj`, `mono-threads-posix.c`, `apphost/static`,
  `System.Native/CMakeLists.txt`, `pal_networking.c`, `pal_threading.c`, `pal_time.c`, `configure.cmake`); the moved
  `offsets-tool.py` (`src/mono/mono/offsets/offsets-tool.py`, now importing `clang.cindex` from the libclang NuGet
  package) auto-merged with both libnx hunks. All 8 added libnx files (`mono-mmap-libnx.c`, `mono-log-libnx.c`,
  `mono-codeman-libnx.c/.h`, `mono-threads-libnx.c`, `SocketAsyncEngine.Libnx.cs`, `Environment.Libnx.cs`,
  `pal_process_libnx.c`) merged untouched.
- **Beyond the conflicts (found by building/booting, all fixed in `1a8c66811`):**
  - `System.Net.Sockets` 10.0 API/item-group changes: `UnixDomainSocketEndPoint.Unix.cs` + `Interop.SocketEvent.cs`
    added to the libnx group, `SocketAsyncContext.Unix.cs` calls `_asyncEngine!.UnregisterSocket(handle)`, literal
    "Handle is already used by another Socket." replaces removed `SR.*` string;
  - minipal host/target split: `minipal/random.c` and `minipal/thread.h` libnx code guarded with
    `TARGET_LIBNX && __SWITCH__` (host `mono-aot-cross` build compiles minipal with host clang);
  - `mono.proj`: libclang package path item condition extended with `TargetsLibnx`; offsets-tool `Exec` now runs only
    when the offsets file is missing, `MonoGenerateOffsetsOSGroups` is set, or `MonoAotCMakeSysroot` is non-empty
    (prevents the host aot-cross phase from re-running the tool without a sysroot);
  - ILLink XML layout: `src/mono/System.Private.CoreLib/src/ILLink/ILLink.LinkAttributes.xml` no longer exists; .NET 10
    input set is `mono/.../ILLink.Descriptors.xml` + `src/libraries/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.Shared.xml`
    + `ILLink.LinkAttributes.Shared.xml` (consumers must pass these three);
  - `assembly.c` (`#if defined(TARGET_LIBNX)`): after the preload hook returns NULL, probe `assemblies_path` for
    `<name>.dll` with `load_in_path()`. .NET 10's AOT CoreLib image now references
    `System.Runtime.Serialization.Formatters` and `System.Diagnostics.DiagnosticSource`; `load_aot_module()` loaded
    them during `mono_init()` before any preload hook exists, fell into the managed `Resolving` event and deadlocked
    on `mono_image_lock(corlib)` (`STUCK` in NeXium at `mutexLock`). The runtime fallback keeps existing launchers
    unchanged.
  - `mono-aot-alc-resolve` (terrabuilder patch, used in `libnx-v9.0.23`) is **reverted** on `libnx-net10`: it was
    first suspected for the deadlock but the real cause was the `assembly.c` preload gap; custom-ALC mods need a
    .NET 10-specific fix if required. `mono-coop-managed-allocator` and the `strftime` fix remain.
- **Build recipe in the branch (`libnx-net10/`):** Docker image `net10-mono-build:local` (= rel-3 toolchain + `clang-19
  lld-19 libclang-19-dev llvm-19` + .NET SDK 10.0.115), `git archive HEAD` source (LF line endings), target Release
  build (~19 min cold), offsets, host aot-cross, LLVM aot-cross, `gather_sdk.sh` (tar.gz), `hello_net10.sh`.
- **Validation (details: `StardewMAPI-nx` `docs/research/mono-dotnet10-port.md`):**
  - `net10.0` hello NRO (56,337,892 B) boots in NeXium 0.1.0: `Hello …`, `Are we on switch? True`, **`Runtime: 10.0.16`**,
    `Sum of squares 1..10 = 385`, clean exit (`Terminating application`); runtime trace shows
    `Assembly found in assemblies_path: 'System.Runtime.Serialization.Formatters'`.
  - `patch-bcl` on the .NET 10 Release `System.Private.Xml.dll`: `Status: Applied, verified=True` — no BCL patch
    re-port needed for net10.
  - LLVM `--aot=llvm` on `hello.dll`: `Compiled: 1320/1320`, `.text` main 17,980 B + sidecar 385,768 B = 403,748 B vs
    727,372 B plain (−44.5 %, small module); object-level only (not linked/booted as an LLVM NRO).
  - Sizes: 171 framework DLLs 16,640,512 B (+3 DLLs vs net9); `System.Private.CoreLib.dll` 4,983,296 B (rel-3
    5,572,096); `libmonosgen-2.0.a` 50,941,294 B, 285 objects, `.text` 2,378,884 B (rel-3 2,384,388 B); native libs
    add separate `libbrotlienc.a`/`libbrotlidec.a`/`libbrotlicommon.a`/`libz.a`; `illink.dll` 748,544 B (`net10.0`);
    `mono-aot-cross` non-LLVM 3,619,472 B (`10.0.16.0`), LLVM 16,685,544 B (`LLVM: yes(1900)`) + `opt`/`llc`/`libc++`.
- **Full-game Docker validation (2026-12-22, `StardewMAPI-nx` `docs/research/dotnet10-status.md`):** with the
  `sdk-release-net10` toolchain image (`:20260219-rel3-sdk-net10`), the production mod configuration
  (`stage_aot.sh --extra-library-trim --aot-dedup --llvm` → `stage_link.sh`) completes on .NET 10:
  - ILLink 84 trimmed DLLs (17,505,792 B), 207 warnings, **0 errors** (net9 production build: 216 warnings,
    0 errors); `patch-bcl` `Applied, verified=True` on the net10 Release `System.Private.Xml.dll`.
  - AOT 85 modules (84 + dedup container), 149,252/150,060 methods, AOT `.text` 61,149,648 B (`--llvm --aot-dedup`).
  - `stage_link` **OK**: NRO **147,102,828 B** (net9 145,237,472 B, +1.28 %), CALL26 status `ok`, headroom
    **61,247,512 B ≈ 58.4 MiB** of 128 MiB (net9 59.5 MiB).
  - Hello fixture built with the repo scripts: OK, NRO 58,987,996 B, boots in NeXium 0.1.0 (`DEDUP_HELLO_OK
    checksum=5410`, clean exit).
  - Standard "extras rooted" mod config (no `--extra-library-trim`) fails at the same `SMAPI.Toolkit.dll`/Markdig
    module on both net9 and net10 (pre-existing; use `--extra-library-trim` or ship `Markdig.dll`).
- **Not validated here:** NeXium boot of the full-game NRO on net10 (only the net10 hello NRO was booted); real
  Switch V2 hardware (SMAPI startup, save/load on the BCL-patched net10 `System.Private.Xml.dll`, mods,
  `System.Net.Sockets` net10 changes, GC/FPS); interpreter / Mono JIT; ILLink Release on game roots
  (`--disable-opt ipconstprop` removal untested); LLVM sidecar link/boot of the full game on .NET 10 (LLVM modules
  compiled and sidecars linked as part of the full `stage_link` run; the full NRO boot is still pending); custom-ALC
  (`mono-aot-alc-resolve`) on .NET 10 (reverted).
- **Value note:** .NET 10 LTS is a support/security/BCL step (net9.0 out of support since 2026-11-10; .NET 10 LTS to
  Nov 2028), not a Mono full-AOT speed lever: native `libmonosgen` `.text` is unchanged, and the Release BCL is the
  actual size/performance lever from the v9.0.23 work. .NET 11 is not planned (more conflicts, Mono de-emphasized
  upstream; .NET 10/11 performance work is CoreCLR/NativeAOT).

### 6. LLVM AOT (`--aot=llvm`)

- The target `libmonosgen-2.0.a` already defines the LLVM helper stubs (`llvmonly-runtime.c`, C++ EH helpers), so
  no target runtime change is needed for LLVM-compiled objects.
- `libnx-v9.0.23` builds the host `mono-aot-cross` with LLVM via the `mono-nx` fork (`LLVM=1
  CONFIGURATION=Release ./build_mono.sh`): `.../build.sh -s mono /p:AotHostArchitecture=x64 /p:AotHostOS=linux
  /p:MonoCrossAOTTargetOS=libnx /p:SkipMonoCrossJitConfigure=true /p:BuildMonoAOTCrossCompilerOnly=true
  /p:MonoAOTEnableLLVM=true /p:Compiler=clang-19`. The offsets step restores Microsoft's pinned Mono LLVM NuGet
  packages (`Microsoft.NETCore.Runtime.Mono.LLVM.{Sdk,Tools}` 19.1.0-alpha.1.26505.5). The image needs `clang-19`,
  `lld-19` and `llvm` (`llvm-ar` for `configuretools`); Debian bookworm's packages work in the mono-nx Docker base.
- Result in the SDK: `mono-aot-cross` (Mono 9.0.23.0, `LLVM: yes(1900)`, cooperative suspend) + `opt` + `llc`
  (LLVM 19.1.0 Optimized build) + `libc++.so.1` + `libc++abi.so.1` in
  `artifacts/bin/mono/linux.x64.Release/cross/linux-x64/libnx-arm64/`.
- LLVM `--aot=llvm` trials on representative modules reproduce the previously measured `.text` reductions:
  `System.Private.Xml.dll` 5,853,488 → 4,720,580 B (−19.4 %), `ContentReaders.dll` 1,478,448 → 1,136,104 B (−23.2 %).
  Sidecar linking and booting with this exact LLVM package version are validated downstream on real Switch V2 by
  `StardewMAPI-nx`: full Stardew Valley + SMAPI build with LLVM AOT and Mono AOT dedup (82 modules +
  `aot-instances.dll`), 60 FPS in vegetation and clean JSON save/load (see `docs/FORKS.md` there).

---

## Release SDK `sdk-release-net10` (current, .NET 10 LTS)

- **Release page / assets:** <https://github.com/DreadLord025/mono-nx/releases/tag/sdk-release-net10>
  - `mono-nx-sdk-net10-linux-x64-release.tar.gz` — 127,659,627 B — SHA-256
    `b38c0abfaf1c79211c74188ccee32bc3ba4596a8c949c25c44c10c1257f24830` (GitHub asset digest verified)
  - `SHA256SUMS` — 109 B (`sha256sum -c SHA256SUMS`)
- **Source:** `libnx-net10` @ `3d5179750` (annotated tag `sdk-release-net10`; now also the tree of default `libnx` plus
  the fork docs commit), built with the `libnx-net10/` recipe in the branch (Docker image `net10-mono-build:local`:
  devkitA64 20260219 + `clang-19 lld-19 libclang-19-dev llvm-19` + .NET SDK 10.0.115; target Release build, offsets,
  host and LLVM `mono-aot-cross`, `gather_sdk.sh`).
- **Contents:** rel-3 SDK layout with `net10.0` / Release paths — ICU 77.1 (`icudt77l.dat`; reused from rel-3, same
  mono-nx ICU build), `mono/libnx.arm64.Release/` (`System.Private.CoreLib.dll` 4,983,296 B + Mono headers),
  `runtime/net10.0-libnx-Release-arm64/` (171 framework DLLs, 16,640,512 B), `Mono.Linker/Release/net10.0/illink.dll`,
  `native/net10.0-libnx-Release-arm64/` (`libSystem.Native.a`, `libSystem.Globalization.Native.a`,
  `libSystem.IO.Compression.Native.a` 44 KB + separate `libbrotlienc.a`, `libbrotlidec.a`, `libbrotlicommon.a`,
  `libz.a`), `obj/mono/libnx.arm64.Release/out/lib/libmonosgen-2.0.a` (50,941,294 B) + mono component libs, and
  `bin/mono/linux.x64.Release/cross/linux-x64/libnx-arm64/` with LLVM-enabled `mono-aot-cross` (Mono 10.0.16.0,
  `LLVM: yes(1900)`), `opt` + `llc` (LLVM 19.1), `libc++.so.1`, `libc++abi.so.1`.
- **ILLink XML gap in the published tarball:** the tarball contains
  `dotnet_runtime/src/mono/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.xml` but **not** the two shared .NET 10
  inputs `dotnet_runtime/src/libraries/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.Shared.xml` and
  `ILLink.LinkAttributes.Shared.xml`. Consumers pass the SDK copies when present or the vendored byte-identical copies
  from `StardewMAPI-nx` `scripts/aot-trim/dotnet10-illink/` (SHA-256 `33d78208…` / `93b91dc1…`). `DreadLord025/mono-nx`
  `gather_sdk.sh` was fixed (2026-12-22) to auto-detect `net10.0` and pack all three XMLs into newly built net10
  archives; the published tarball was not rebuilt/replaced.
- **Validation** (full data: `StardewMAPI-nx` `docs/research/mono-dotnet10-port.md` and `dotnet10-status.md`):
  - `net10.0` hello NRO 56,337,892 B boots in NeXium 0.1.0 and prints `Runtime: 10.0.16` (clean exit);
  - `patch-bcl` on .NET 10 Release `System.Private.Xml.dll`: `Applied, verified=True`;
  - LLVM `--aot=llvm` on `hello.dll`: `Compiled: 1320/1320`, `.text` object 403,748 B vs 727,372 B plain (−44.5 %,
    object level only).
  - **Full game + SMAPI + mods in Docker** (production `--extra-library-trim --aot-dedup --llvm` →
    `stage_link.sh`): OK — 84 trimmed DLLs, 0 ILLink errors, 85 AOT modules, 149,252/150,060 methods,
    NRO **147,102,828 B**, CALL26 status `ok`, headroom **61,247,512 B (58.4 MiB)**. Hello fixture with repo scripts:
    NRO 58,987,996 B, boots in NeXium (`DEDUP_HELLO_OK checksum=5410`).
  - **Not yet run:** NeXium boot of the full-game NRO on net10; real Switch hardware (SMAPI startup, save/load, mods,
    sockets, FPS); interpreter / Mono JIT; ILLink Release on game roots; custom-ALC (`mono-aot-alc-resolve`) support on
    .NET 10 (patch reverted on this line).
- **Consumer changes** (`StardewMAPI-nx` `docs/research/mono-dotnet10-port.md` §6 and `dotnet10-status.md`):
  `stage_aot.sh` paths for `net10.0-libnx-Release-arm64` / `Mono.Linker/Release/net10.0` / `linux.x64.Release`, the
  three .NET 10 ILLink XMLs (`mono/.../ILLink.Descriptors.xml`, `libraries/.../ILLink.Descriptors.Shared.xml`,
  `ILLink.LinkAttributes.Shared.xml`); `src/native/Makefile` Release/net10.0 paths + the separate brotli/zlib
  archives; hello project `net10.0` + SDK 10.0.115; 3 new `CryptoNative_*` OpenSSL-shim stubs.
  `System.Globalization.Native` still links the ICU 77 archives from the same SDK tree.
- **License/notices:** dotnet/runtime + Mono (MIT), ICU (Unicode License), LLVM 19 `opt`/`llc`/`libc++`
  (Apache-2.0 WITH LLVM-exception, from Microsoft's pinned NuGet packages). No game files, keys or firmware.

---

## Legacy Release SDK `sdk-release-v9023` (retired .NET 9 — release removed)

- **Status:** the GitHub release and tag `sdk-release-v9023` were deleted from `DreadLord025/mono-nx` on 2026-12-22
  (old .NET 9 runtime retired). The source branch `libnx-v9.0.23` was deleted from this fork; its source remains at
  tag `sdk-release-v9023` (`4ccf7cb0d`).
- **Historical asset:** `mono-nx-sdk-linux-x64-release.zip` — 119,094,436 B — SHA-256
  `e195962ae57bb8e2f69b272b33805430e3a9b691d1f56948681d1ef60553ca26` (+ `SHA256SUMS`,
  `mono-nx-sdk-linux-x64-release.files.sha256`, 492 files); contents: rel-3 layout with `Release` paths, ICU 77.1,
  168 framework DLLs (net9.0), `Mono.Linker/Release/net9.0`, `libmonosgen-2.0.a` (9.0.23 Release), LLVM-enabled
  `mono-aot-cross` tool set.
- **Historical validation** (full data: `StardewMAPI-nx` `docs/research/mono-sdk-release.md`): drop-in for
  `stage_aot.sh`; hello-world AOT + link + NeXium boot vs rel-3 SDK: NRO 61,465,060 → 55,476,196 B (−9.74 %), ELF
  `.text` −13.3 %, AOT objects −21.0 %, runtime `9.0.23`; LLVM `--aot=llvm` module trials `.text` −19.4 %
  (`System.Private.Xml`), −23.2 % (`ContentReaders`); validated downstream on real Switch V2 for the full 82-module
  Stardew Valley 1.6.15 + SMAPI 4.5.2 build with LLVM AOT + Mono AOT dedup — AOT `.text` 60.2 MB vs 102.4 MB
  (−41 %), NRO 144.7 MB vs 202.1 MB, CALL26 headroom 62.5 MiB vs 20.8 MiB, first load 15 s / reload 10.5 s / save
  ~0.7 s, 60 FPS in farm vegetation (details in `StardewMAPI-nx` `docs/FORKS.md` and `docs/research/*`).
- **License/notices:** same as `sdk-release-net10`.

---

## Supported configurations

| Configuration | Status | Notes |
| --- | --- | --- |
| **net10.0 / Release / arm64 libnx** | **Current default — built, SDK-hello-validated in NeXium, full game/SMAPI pipeline validated in Docker** | `libnx` / `libnx-net10` @ `3d5179750` (v10.0.16 base); `sdk-release-net10`. Full game NRO 147.1 MB, CALL26 headroom 58.4 MiB; NeXium full-game boot + real Switch hardware pending. |
| net9.0 / Debug / arm64 libnx | Historical (retired net9 line) | Former upstream rel-3 state; no longer built as default. |
| net9.0 / Release / arm64 libnx | **Retired** (`libnx-v9.0.23` branch deleted, `sdk-release-v9023` release removed) | Old `.NET 9.0.23` Line: full Stardew Valley + SMAPI LLVM AOT + dedup validated historically in NeXium and on real Switch V2; source at tag `sdk-release-v9023` (`4ccf7cb0d`). Out of support. |
| Host for `mono-aot-cross` | linux-x64 | Cross compiler targeting `libnx-arm64`; LLVM-enabled variant in `sdk-release-net10`. |
| Build environment (net10, current) | `stardewmapi-nx-toolchain:20260219-rel3` + `clang-19 lld-19 libclang-19-dev llvm-19` + .NET SDK 10.0.115 | See `libnx-net10/Dockerfile` + `README.md` in the branch (`.NET 10` `global.json` 10.0.115). |
| Build environment (net9, legacy) | `devkitpro/devkita64:20260219` + .NET SDK 9.0.121 + CMake 3.22.1 + clang/libclang + `clang-19 lld-19 llvm` for LLVM | Old `DreadLord025/mono-nx` `Dockerfile` flow; only for the retired v9 line. |

---

## What works / does not work

**Works** (with `DreadLord025/mono-nx` or `exelix11/mono-nx` launcher):

- Mono interpreter and Mono full/static AOT on arm64 Horizon; common BCL (`List`, `StringBuilder`, LINQ, XML,
  JSON, regex, ...), threads, async, filesystem (newlib + `sdmc:/` paths), sockets, HTTP-only `HttpClient`.
- P/Invoke only for statically linked libraries (dispatch tables in the launcher or AOT `direct-pinvoke`).
- Unit tests through the xunit `test_runner`.
- With `libnx` / `libnx-net10` and `sdk-release-net10`: the same runtime fixes (except `mono-aot-alc-resolve`,
  reverted on .NET 10) plus .NET 10's LTS BCL/Mono changes; hello `net10.0` NRO boots in NeXium (`Runtime: 10.0.16`),
  the existing `patch-bcl` edits apply to the .NET 10 Release `System.Private.Xml.dll`, and the full game/SMAPI/mod
  ILLink → AOT → link → NRO pipeline passes in Docker (NRO 147.1 MB, CALL26 headroom 58.4 MiB). The `assembly.c`
  `assemblies_path` fallback is required for .NET 10 because CoreLib's AOT module now references other framework
  assemblies at `mono_init()`.
- With the retired `libnx-v9.0.23` / `sdk-release-v9023` (historical, removed): atomic `File.Move` overwrite on SD
  (`rename()` emulation), `File.Copy` without `fchmod` failures, SGen 16 MB nursery alignment on 4 MB-aligned arenas,
  managed thread exit (TLS destructors), AOT-only switch tables without codeman aliasing, custom-ALC module
  references in AOT; full-game hardware validation was completed on that .NET 9 line only.

**Does not work / not implemented** (upstream port limitations):

- HTTPS and most of `System.Security` (no OpenSSL port in this build).
- Dynamic loading (`dlopen`), arbitrary P/Invoke, Mono JIT for runtime-loaded code (no RWX mappings on HOS; use
  the interpreter or full AOT).
- Unimplemented OS APIs such as `Console.Read`, `Console.Clear`, `Process`, WinForms, Unity.
- There is no official support: **do not open issues on `dotnet/runtime`** for the `libnx` port. Open issues in
  `DreadLord025/mono-nx` or this fork instead.

**Known port caveats**

- `mono.log` is written to `.//mono.log` (current working directory), not rotated; the timestamp format fix is in
  `libnx` / `libnx-net10` (patch 0002 for the old upstream `libnx` checkout).
- The fake-mmap arena size and position are decided by the launcher's `__libnx_initheap` override (`mono-nx`
  `native/shared/heap.c`: constrained heaps <= 2 GiB give newlib 2/3 and Mono 1/3; full heaps keep 50/50).
- `rename()` does not overwrite on Horizon — fixed in `libnx` / `libnx-net10` (and historically in `libnx-v9.0.23`)
  (`pal_io.c`); avoid overwrite-by-rename in managed code on the old upstream checkout.
- Emulated TLS uses a bitmap; NULL-value destructor semantics fixed in `libnx` / `libnx-net10` (and `libnx-v9.0.23`)
  (`mono-tls.c`).
- Release builds fail without the `SocketAsyncEngine.Libnx.cs` DEBUG guard (`patches/runtime/0001-...` on the old
  upstream checkout; committed on `libnx` / `libnx-net10`).
- `notes/` and `docs/` in the upstream tree are the dotnet/runtime documentation; nothing there is changed by
  this fork. The fork-specific documentation is this `README.md` (fork overview), `FORK_NOTES.md` (details) and `DreadLord025/mono-nx` `README.md` / `notes/`.

---

## Usage / migration notes

- **Using the current default (.NET 10 LTS, recommended):**
  `git clone --depth=1 https://github.com/DreadLord025/dotnet_runtime.git` (default branch `libnx`, identical tree to
  `libnx-net10`; or `git checkout sdk-release-net10` for the exact SDK source commit `3d5179750`). The build recipe
  lives in `libnx-net10/` inside the branch; consumer-side path changes are listed in `StardewMAPI-nx`
  `docs/research/mono-dotnet10-port.md` §6 and `docs/research/dotnet10-status.md`. `DreadLord025/mono-nx`
  `build_mono.sh` + `gather_sdk.sh` (with the .NET 10 SDK; `gather_sdk.sh` auto-detects `net10.0` and packs the three
  ILLink XMLs) are the generic flow. If git complains about ambiguity between the branch name `libnx-net10` and the
  `libnx-net10/` directory, use `refs/heads/libnx-net10` or `--` (or just use `libnx`).
- **Using the .NET 10 prebuilt SDK:** download `mono-nx-sdk-net10-linux-x64-release.tar.gz` from the
  [`sdk-release-net10`](https://github.com/DreadLord025/mono-nx/releases/tag/sdk-release-net10) release, verify
  SHA-256 `b38c0abf…`, extract into the toolchain image (`/opt/mono-nx-sdk`); paths contain `net10.0` / `Release`.
  Keep the rel-3 ICU 77 archives/`icudt77l.dat` available (the tarball includes `icu/` from the same SDK tree). The
  tarball lacks `ILLink.Descriptors.Shared.xml` / `ILLink.LinkAttributes.Shared.xml` — pass them from the SDK tree or
  the vendored `StardewMAPI-nx` `scripts/aot-trim/dotnet10-illink/` copies.
- **Retired .NET 9 line (historical):** the `libnx-v9.0.23` branch was deleted and the `sdk-release-v9023` release/tag
  removed; the old source is reachable at tag `sdk-release-v9023` (`4ccf7cb0d`) and the historical source of the
  `libnx-v9.0.23` commits is preserved in this fork's git history. No new builds should target it (.NET 9 is out of
  support since 2026-11-10).
- **Old upstream `exelix11/dotnet_runtime` `libnx` checkout:** apply `DreadLord025/mono-nx` `patches/runtime/*`
  (unchanged legacy patches for the 9.0.3-era port); `build_mono.sh` applies them idempotently and also skips them
  when already committed.
- **History:** the default `libnx` ref was rewritten on 2026-12-22 from the old docs-only .NET 9 base (`4c1e33df`) to
  the .NET 10 LTS tree (`3d5179750` + docs); `libnx-net10` was fast-forwarded to the same commit. Upstream
  `exelix11/dotnet_runtime` history is untouched; the old .NET 9 commits remain reachable through tag
  `sdk-release-v9023`.

---

## Credits and license

- **exelix11** — the `libnx` port (`exelix11/dotnet_runtime` `libnx` branch), all 16 port commits and the 8 added
  files in this branch's base.
- **John Uzoka (terrabuilder-nx)** — the seven runtime fixes listed above from
  `JohnUzoka/dotnet_runtime` branch `terrabuilder-nx` (plus the Release socket-engine guard and the LLVM AOT recipe).
- **Microsoft / .NET team and the Mono project** — dotnet/runtime, Mono, CoreLib and the BCL (v9.0.23 servicing,
  .NET 10 `v10.0.16` LTS base, Mono LLVM NuGet packages).
- **devkitPro / libnx / switchbrew** — devkitA64 toolchain, libnx headers and libraries.
- **Other mono-nx forks** (zxkzxx/SVPC-NX, pixelomer/mono-nx, ...) — Release SDK builds, LLVM AOT recipes and
  runtime fixes that informed this work.

License: **MIT** (the dotnet/runtime license; see `LICENSE.TXT` at the repository root on any branch). This fork
does not change licensing; all upstream copyright headers and third-party notices remain in place. LLVM binaries,
if you build them, are under Apache-2.0 with the LLVM exception and are not distributed in this repository (the
prebuilt SDK release on `DreadLord025/mono-nx` contains LLVM 19 `opt`/`llc`/`libc++` from Microsoft's pinned NuGet
packages; see that release's notes).
