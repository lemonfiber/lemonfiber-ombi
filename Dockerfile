# Ombi reaching TMDb over https: tmdb-https.patch changes one literal in Ombi's
# Ombi.Api.External, rebuilt from the commit and toolchain the release was built with.
# The build fails unless the unpatched rebuild is byte for byte the assembly in the
# release, and unless the bytes it overwrites in Ombi's single-file bundle are that
# assembly. NOTICE.md tells what is changed, beside Ombi's licence in the image. Ombi
# starts as uid and gid 1000 unless it is run as another user, which may write the
# index.html Ombi rewrites as it starts.

FROM lscr.io/linuxserver/ombi:v4.53.10-ls281@sha256:b779b2a5593bc3a79f51aa5a25bcb7b88cc321cf3d6189167b6e47a915ae1ddc AS upstream

FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:8.0.421@sha256:fc69dc5e0c9789adaac5c8efce71ead4d016a51318667c4f26ce93574b1b9403 AS assembly
ARG OMBI_COMMIT=f1bdb60fa2444b1b78f40f8be625aff7aa246ff4
ARG RELEASED=820d6fd2f9a11ea5f2119108254add3c188491bba76afb21a519ed1d739f4fdc
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 HOME=/home/runner NUGET_PACKAGES=/home/runner/.nuget/packages
WORKDIR /home/runner/work/Ombi/Ombi
RUN git init -q . \
 && git remote add origin https://github.com/Ombi-app/Ombi.git \
 && git fetch -q --depth 1 origin "$OMBI_COMMIT" \
 && git checkout -q FETCH_HEAD
WORKDIR /home/runner/work/Ombi/Ombi/src/Ombi.Api.External
RUN dotnet build -c Debug -p:Version=4.53.10 -nologo -v q \
 && echo "$RELEASED  bin/Debug/net8.0/Ombi.Api.External.dll" | sha256sum -c -
COPY tmdb-https.patch /tmdb-https.patch
RUN git -C /home/runner/work/Ombi/Ombi apply /tmdb-https.patch \
 && dotnet build -c Debug -p:Version=4.53.10 -nologo -v q \
 && cp bin/Debug/net8.0/Ombi.Api.External.dll /patched.dll

ARG TARGETARCH
COPY --from=upstream /app/ombi/Ombi /Ombi
RUN case "$TARGETARCH" in amd64) at=128914624 ;; arm64) at=139096064 ;; *) exit 1 ;; esac \
 && size=$(stat -c %s /patched.dll) \
 && test "$size" -eq 731136 \
 && held() { tail -c +$((at + 1)) /Ombi | head -c "$size" | sha256sum | cut -d' ' -f1; } \
 && test "$(held)" = "$RELEASED" \
 && dd if=/patched.dll of=/Ombi bs=4096 seek="$at" oflag=seek_bytes conv=notrunc status=none \
 && test "$(held)" = "$(sha256sum /patched.dll | cut -d' ' -f1)"

FROM lscr.io/linuxserver/ombi:v4.53.10-ls281@sha256:b779b2a5593bc3a79f51aa5a25bcb7b88cc321cf3d6189167b6e47a915ae1ddc
COPY --from=assembly /Ombi /app/ombi/Ombi
COPY NOTICE.md LICENSE /app/ombi/
RUN chmod 0666 /app/ombi/ClientApp/dist/browser/index.html
ENV TMPDIR=/tmp
WORKDIR /app/ombi
USER 1000:1000
ENTRYPOINT ["/app/ombi/Ombi", "--storage", "/config", "--host", "http://*:3579"]
