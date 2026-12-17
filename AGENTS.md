# AGENTS.md — lemonfiber-ombi

> **Start at the roadmap and board on [lemonfiber.app](https://lemonfiber.app),
> rendered from the report of where every unreleased version stands. Then the
> rules** every repository shares:
> [working in the repositories](https://github.com/lemonfiber/spec/blob/main/50-governance/working-in-the-repositories.md)
> and [the rules for agents](https://github.com/lemonfiber/spec/blob/main/50-governance/ai-contributors.md).
> This file holds only what is true of this repository.

## What this repo is

The image of the request service standing in for Seerr: `ghcr.io/lemonfiber/ombi`, which
`lemonfiber-plugins/ombi` runs as its upstream (`OPS-R93`). See the spec:
[`30-repos/lemonfiber-ombi.md`](https://github.com/lemonfiber/spec/blob/main/30-repos/lemonfiber-ombi.md).

## The rules you cannot break

- **Ombi reaches The Movie Database over https, never plain http.** `tmdb-https.patch`
  changes `TheMovieDbApi.cs`'s `BaseUri`, so the key Ombi sends there is not readable on
  the way and the lookup leaves through the egress, which tunnels only.
- **Only `Ombi.Api.External` changes.** Ombi ships as one .NET single-file executable. The
  build stage rebuilds that one assembly from the commit Ombi's release was built from,
  with the .NET SDK that built it, and fails unless the rebuild without the patch is byte
  for byte the assembly in the release. It then writes the patched rebuild over the same
  assembly inside the executable, at the offset the executable's bundle manifest names for
  each architecture, and fails unless the bytes it overwrites are the release's assembly
  and the patched one is the same size. An Ombi bump moves the commit, the SDK, the
  release's digest and both offsets together; never loosen a check.
- **The patch is applied with `git apply` in a build stage.** An Ombi whose code the patch
  no longer fits fails the build: refresh the patch against the new release's file.
- **GPL-2.0-only, as Ombi.** The patch is a modification of Ombi, so this repository and the
  image are under Ombi's licence. `NOTICE.md` names the file the patch changes, the assembly
  it rebuilds and the date, and goes into the image beside Ombi with `LICENSE`: change it
  with the patch.
- **Ombi starts as whoever runs it.** Run as root, the image starts linuxserver.io's init,
  which drops to `PUID` and `PGID`; run as any other user, it starts `/app/ombi/Ombi` itself
  on Ombi's default port, 5000, since that init cannot drop to its own user from there.
- **Every base image is pinned by tag and digest** (ADR-0025). The last `FROM` is Ombi's,
  and its tag is the `built_on.release` `lemonfiber-plugins/ombi`'s manifest declares.
- **The manifest is `lemonfiber-plugins/ombi`'s.** Its posture, its recordings and its adapter
  live there, and a change here is proved against that manifest's `main`.
- **No code of our own here.** Every check is spec's shared workflows'.
