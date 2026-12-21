# .NET 10 LTS libnx Mono build image for dotnet_runtime branch libnx-net10.
# Base: devkitA64 20260219 + mono-nx rel-3 ICU (libnx) + cmake 3.31 (same as mono-nx rel-3 image).
FROM stardewmapi-nx-toolchain:20260219-rel3

# LLVM 19 tools for Mono LLVM AOT cross compiler (dotnet_runtime pins LLVM 19.1.0-alpha.1.25461.1)
RUN apt-get update && DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends clang-19 lld-19 libclang-19-dev llvm-19 \
    && rm -rf /var/lib/apt/lists/*

# .NET SDK pinned by dotnet/runtime global.json (10.0.115)
RUN curl -sSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh \
    && bash /tmp/dotnet-install.sh --channel 10.0 --version 10.0.115 --install-dir /usr/local/dotnet-10 \
    && rm /tmp/dotnet-install.sh

RUN for t in ar nm ranlib strings link objdump readelf objcopy; do ln -sf /usr/bin/llvm-$t-19 /usr/local/bin/llvm-$t; done`nENV DOTNET_ROOT=/usr/local/dotnet-10
ENV PATH=/usr/local/dotnet-10:/usr/local/dotnet:/opt/devkitpro/tools/bin:/opt/devkitpro/devkitA64/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
ENV ICU_NX_INSTALL_DIR=/opt/mono-nx-sdk/icu/libnx
ENV NUGET_PACKAGES=/build/nuget-packages
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1
ENV DOTNET_NOLOGO=1

WORKDIR /build
ENTRYPOINT ["/bin/bash", "-c"]
CMD ["exec /bin/bash"]
