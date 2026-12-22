# dotnet_runtime — DreadLord025 fork (`.NET` on Nintendo Switch homebrew)

> **Fork of [exelix11/dotnet_runtime](https://github.com/exelix11/dotnet_runtime)**, which is itself a fork of
> [dotnet/runtime](https://github.com/dotnet/runtime). The default `libnx` branch is now the **.NET 10 LTS** line:
> exelix11's libnx port rebased onto upstream `dotnet/runtime` **`v10.0.16`** (release/10.0, supported to Nov 2028),
> with Release/build fixes and a self-contained build recipe. The older .NET 9.0.23 line (`libnx-v9.0.23`) is
> **retired**.
> **All credit for the original port belongs to exelix11.** This fork is maintained to power
> [StardewMAPI-nx](https://github.com/DreadLord025/StardewMAPI-nx) and publishes validated runtime bases and prebuilt
> Release + LLVM SDKs for the Switch homebrew toolchain.

This README describes what this fork adds, why, what is validated, and what still has limitations. Full details —
branch map, per-commit tables, build recipes, caveats, credits — are in [`FORK_NOTES.md`](FORK_NOTES.md) on this
branch. The original upstream README lives in the upstream repository and its git history; nothing here is an official
`dotnet/runtime` release.

---

## Why this fork exists

[StardewMAPI-nx](https://github.com/DreadLord025/StardewMAPI-nx) offline-compiles a desktop .NET game and its mods
ahead of time for the Nintendo Switch (Mono full AOT, no JIT). That needs a **Release-built, LLVM-enabled, fixed**
libnx Mono runtime/BCL on a supported .NET line — the upstream `libnx` branch was a .NET 9.0.3-era Debug port that
predated .NET 9 servicing, is out of support (Nov 2026), and lacked several real-device runtime fixes. This fork
supplies that foundation on **.NET 10 LTS**, keeps it minimal, and publishes the exact source refs behind the prebuilt
SDKs.

### Branches (2 active + retired .NET 9 line)

| Branch / tag | State | What it is |
| --- | --- | --- |
| **`libnx`** (default) | **current default** | **.NET 10 LTS base**: same tree as `libnx-net10` @ `3d5179750` (annotated tag `sdk-release-net10`) plus this updated fork `README.md` / `FORK_NOTES.md` (docs only on top of the tagged source). |
| **`libnx-net10`** | current alias | Identical commit to `libnx`; kept as a named alias for the .NET 10 LTS line. Use `refs/heads/libnx-net10` (or `--`) in git commands because the recipe directory `libnx-net10/` inside the branch shares the name. |
| `libnx-v9.0.23` @ `4ccf7cb0d` | **retired — branch deleted** | Old .NET 9.0.23 Release base (tag `sdk-release-v9023`). Not maintained; the GitHub branch and the matching `sdk-release-v9023` release were removed on 2026-12-22. Source history is preserved in this fork at tag `sdk-release-v9023` (`4ccf7cb0d`). |

Provenance tags pushed to this fork: `v10.0.16` (`e90aefe1c`, upstream .NET 10 LTS base), `v9.0.23`
(`9d2830390`, old .NET 9 servicing base), `sdk-release-net10` (annotated → `3d5179750`), `sdk-release-v9023`
(annotated → `4ccf7cb0d`, retired line).

### Prebuilt SDK

The matching **Release + LLVM 19.1** .NET 10 SDK is attached to the
[`DreadLord025/mono-nx`](https://github.com/DreadLord025/mono-nx) fork (which holds the launcher and SDK build scripts):

| Release | Source | Asset |
| --- | --- | --- |
| [`sdk-release-net10`](https://github.com/DreadLord025/mono-nx/releases/tag/sdk-release-net10) (**.NET 10 LTS, current**) | `libnx-net10` @ `3d5179750` (tag `sdk-release-net10`) | `mono-nx-sdk-net10-linux-x64-release.tar.gz` — 127,659,627 B, SHA-256 `b38c0abfaf1c79211c74188ccee32bc3ba4596a8c949c25c44c10c1257f24830` (+ `SHA256SUMS`) |

The SDK contains the Release BCL/framework (171 DLLs, `net10.0`), Release `libmonosgen-2.0.a` (Mono 10.0.16), ILLink
10 (`Mono.Linker/Release/net10.0`), native static libs (incl. brotli + zlib), ICU 77.1 and a `mono-aot-cross` built
with LLVM 19.1 (`LLVM: yes(1900)`) plus `opt`/`llc`/`libc++`. See `FORK_NOTES.md` for layouts and build commands.

> **Note on the published `sdk-release-net10` tarball:** it predates the `gather_sdk.sh` fix in `DreadLord025/mono-nx`
> and therefore does **not** include `src/libraries/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.Shared.xml`
> or `ILLink.LinkAttributes.Shared.xml` (only `src/mono/System.Private.CoreLib/src/ILLink/ILLink.Descriptors.xml`).
> Consumers must pass those two XMLs from the SDK tree or from vendored copies (`StardewMAPI-nx`
> `scripts/aot-trim/dotnet10-illink/`, SHA-256 `33d78208…` / `93b91dc1…`); `mono-nx` `gather_sdk.sh` now packs them
> automatically into newly built net10 archives (the published tarball was not rebuilt/replaced).

The old `sdk-release-v9023` (.NET 9) release and tag were **retired** on 2026-12-22 (release removed; historical asset
was `mono-nx-sdk-linux-x64-release.zip`, 119,094,436 B, SHA-256
`e195962ae57bb8e2f69b272b33805430e3a9b691d1f56948681d1ef60553ca26`; source at tag `sdk-release-v9023`).

---

## What this fork changes (and the benefit)

### `libnx` / `libnx-net10` — .NET 10 LTS foundation (`sdk-release-net10`)

- **Port rebased onto upstream .NET 10.0.16 LTS** (`v10.0.16`, 2026-12-08): 3-way merge of the exelix11 libnx port
  (`289cdaa5`, base `c97d3a41`) onto `v10.0.16` (18 conflict files resolved across build props/toolchain/sockets/
  CoreLib/Mono/native PAL/offset tooling), 7 terrabuilder-nx fixes re-applied, cooperative-suspend allocator +
  `strftime` fixes, and .NET 10 portability fixes (`System.Net.Sockets` 10.0 API/item-group changes, minipal
  host/target split, `mono.proj` libclang/offsets, ILLink XML layout, `assembly.c` `assemblies_path` fallback for
  early AOT dependency loading). Benefit: the runtime/BCL base is a supported LTS (to Nov 2028) instead of an
  out-of-support .NET 9 snapshot.
- **Self-contained recipe** in `libnx-net10/` (`Dockerfile`, `build_target.sh`, `build_aot.sh`, `gather_sdk.sh`,
  `rebuild_runtime.sh`, `hello_net10.sh`, `README.md`). `mono-nx` `build_mono.sh`/`gather_sdk.sh` (with `.NET 10`
  SDK) are the alternative generic flow.
- **Validated (details below):**
  - **SDK-level:** `net10.0` hello NRO (56,337,892 B) boots in NeXium 0.1.0 printing `Runtime: 10.0.16`; the existing
    `patch-bcl` edits apply to the .NET 10 Release `System.Private.Xml.dll` (`Applied, verified=True`); LLVM
    `--aot=llvm` compiles `hello.dll` (`Compiled: 1320/1320`, `.text` −44.5 % vs plain, object level).
  - **Full game build in Docker:** with the `sdk-release-net10` toolchain image, the production mod configuration
    (`stage_aot.sh --extra-library-trim --aot-dedup --llvm` → `stage_link.sh`) completes on .NET 10 — 84 trimmed
    DLLs, 85 AOT modules, 149,252/150,060 methods, 0 ILLink errors, `stage_link` CALL26 status `ok`,
    **NRO 147,102,828 B**, CALL26 headroom **61,247,512 B (58.4 MiB)** of 128 MiB (see `StardewMAPI-nx`
    `docs/research/dotnet10-status.md`).
- **Not yet validated on .NET 10:** NeXium boot of the full-game NRO (only the net10 hello NRO was booted), real
  Switch hardware (save/load, SMAPI startup, mods, sockets), interpreter mode. `mono-aot-alc-resolve` is **reverted**
  on this line (custom-ALC module resolution not supported on .NET 10 yet). .NET 10 is an LTS/BCL step, not a Mono
  native-speed lever (native `libmonosgen` `.text` is ~unchanged).

### `libnx-v9.0.23` — retired .NET 9 line

Historical only: Release + .NET 9.0.23 servicing merge (out of support since 2026-11-10) + 7 terrabuilder-nx fixes +
3 patches, validated on real Switch V2 for the full game build (`--llvm --aot-dedup`, NRO 144.7 MB). Branch and SDK
release removed; the source is still reachable at tag `sdk-release-v9023` and the full write-up remains in
`FORK_NOTES.md` §"Fork work on `libnx-v9.0.23`".

---

## Pros and cons

**Benefits**

- Ready-to-use .NET 10 LTS Release + LLVM SDK and the exact source refs behind it (reproducible, tagged, SHA-256
  listed).
- Fixes real-device issues (Release sockets guard, rename overwrite/fchmod, fake-mmap alignment, TLS destructors,
  cooperative-suspend allocator/LLVM barrier, AOT switch tables/interpreter unwind, ALO/ALC resolution on v9) without
  changing public APIs or the SD-card layout.
- Full ILLink → AOT → link → NRO pipeline validated on .NET 10 in Docker for the game/SMAPI/mod set; SDK hello boot
  validated in NeXium.
- Upstream history is preserved; `libnx` adds only docs on top of the tagged `libnx-net10` source commit.

**Limitations / caveats**

- Full-game NRO boot in NeXium and real Switch hardware validation on .NET 10 are still pending; `libnx-v9.0.23`
  (the hardware-validated .NET 9 line) is retired and its SDK release removed. Use `sdk-release-net10` / `libnx` for
  current work.
- Upstream port limitations remain: no HTTPS/`System.Security` (no OpenSSL port), no dynamic `dlopen`/arbitrary
  P/Invoke, no JIT for runtime-loaded code on Horizon (use full AOT/interpreter), and unimplemented OS APIs
  (`Console.Read/Clear`, `Process`, WinForms, Unity).
- `mono-aot-alc-resolve` is **reverted** on `.NET 10`; custom ALC module resolution on .NET 10 is not supported yet.
- The branch name `libnx-net10` and the recipe directory `libnx-net10/` inside that branch share a name — use
  `refs/heads/libnx-net10` (or `--`) in git commands when ambiguous (with `libnx` now pointing at the same commit,
  you can also just use `libnx`).
- The published `sdk-release-net10` tarball lacks the two shared ILLink XMLs (see note above); the tarball was not
  replaced.
- This is an unsupported community port: **do not open issues on the real `dotnet/runtime`** for problems here. Open
  an issue in this fork or upstream `exelix11/mono-nx`; maintenance is best-effort for the StardewMAPI-nx use case.

---

## Using it

```bash
# .NET 10 LTS line (default branch)
git clone --depth=1 https://github.com/DreadLord025/dotnet_runtime.git
# then follow libnx-net10/README.md (recipe lives inside the branch)
# or build with DreadLord025/mono-nx: CONFIGURATION=Release LLVM=1 ./build_mono.sh && CONFIGURATION=Release ./gather_sdk.sh

# Legacy .NET 9.0.23 source (retired, tag only; no SDK release)
git clone --depth=1 -b sdk-release-v9023 https://github.com/DreadLord025/dotnet_runtime.git
```

For the prebuilt SDK, download `mono-nx-sdk-net10-linux-x64-release.tar.gz` from the `DreadLord025/mono-nx`
[`sdk-release-net10`](https://github.com/DreadLord025/mono-nx/releases/tag/sdk-release-net10) release, verify the
SHA-256 above, extract into the toolchain image (`/opt/mono-nx-sdk`) and build programs with
[`DreadLord025/mono-nx`](https://github.com/DreadLord025/mono-nx). `.NET 10 LTS` is the default runtime line across
this fork and its consumer projects.

---

## Related repositories

- [`DreadLord025/mono-nx`](https://github.com/DreadLord025/mono-nx) — fork of exelix11/mono-nx: launcher, SDK
  packaging, `CONFIGURATION=Debug|Release`/`LLVM=1` build scripts, runtime patch queue and the `sdk-release-net10`
  SDK release.
- [`DreadLord025/StardewMAPI-nx`](https://github.com/DreadLord025/StardewMAPI-nx) — offline Mono/LLVM AOT baker and
  launcher for Stardew Valley 1.6.15 + SMAPI mods on Switch; downstream consumer and validation vehicle.
- [`exelix11/dotnet_runtime`](https://github.com/exelix11/dotnet_runtime) — the original libnx port (source of this fork).
- [`JohnUzoka/dotnet_runtime`](https://github.com/JohnUzoka/dotnet_runtime/tree/terrabuilder-nx) — terrabuilder-nx
  runtime fixes and Release/LLVM recipes that were cherry-picked here.

---

## Credits and license

- **exelix11** — original libnx port of the .NET 9 Mono runtime, CoreLib/BCL and native PAL to the Switch homebrew
  toolchain; everything here derives from that work.
- **JohnUzoka** — terrabuilder-nx and its dotnet_runtime `terrabuilder-nx` branch (universal libnx runtime fixes,
  Release BCL build, LLVM AOT cross-compiler recipe, cooperative-suspend managed allocator patch, AOT ALC resolve
  patch).
- **pixelomer**, **zxkzxx** — independent mono-nx LLVM AOT helpers and Release SDK / Stardew-on-Switch notes.
- **Microsoft / dotnet team and the Mono project** — dotnet/runtime, Mono runtime/AOT, CoreLib/BCL, LLVM NuGet
  packages (MIT / Apache-2.0 WITH LLVM-exception).
- **Unicode / ICU**, **devkitPro / libnx** — ICU 77.1 data and toolchain/libnx.

This fork keeps upstream licenses: **MIT** for dotnet/runtime/Mono, Unicode License for ICU, Apache-2.0 WITH
LLVM-exception for LLVM. No game files, console keys or firmware are part of this repository or its SDKs. Full
third-party notices: `StardewMAPI-nx` [`THIRD_PARTY_NOTICES.md`](https://github.com/DreadLord025/StardewMAPI-nx/blob/main/THIRD_PARTY_NOTICES.md);
full fork details: [`FORK_NOTES.md`](FORK_NOTES.md).
