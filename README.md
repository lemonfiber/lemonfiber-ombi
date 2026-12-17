# lemonfiber-ombi

The image of the request service in a [lemonfiber](https://github.com/lemonfiber/lemonfiber)
stack standing in for Seerr: Ombi, reaching The Movie Database over https. Ombi v4.53.10 asks
The Movie Database at `http://api.themoviedb.org/3/`, so the key it sends there travels
readable, and a stack's egress refuses a plain http request, since it tunnels and reads
nothing it carries. Here Ombi asks `https://api.themoviedb.org/3/` instead, through the egress
like any other lookup outside the machine, and nothing else of Ombi changes. Run as root, the
image starts linuxserver.io's init; run as any other user, it starts Ombi itself as that user,
on Ombi's own default port, 5000.

This repository builds `ghcr.io/lemonfiber/ombi`. You do not run it yourself:
[`lemonfiber-plugins/ombi`](https://github.com/lemonfiber-plugins/ombi) runs it as the upstream
its adapter speaks lemonfiber's `request.intake` contract for, and pins it by digest.

## What is here

| Path | What it is |
| --- | --- |
| `Dockerfile` | The image, from Ombi's own pinned by tag and digest, with `Ombi.Api.External` rebuilt in a build stage and written over the same assembly inside Ombi's single-file executable |
| `tmdb-https.patch` | The change to Ombi's `src/Ombi.Api.External/ExternalApis/TheMovieDb/TheMovieDbApi.cs`, applied with `git apply` in that stage, so an Ombi whose code it no longer fits fails the build |
| `NOTICE.md` | What the image changes in Ombi, copied into the image beside Ombi with `LICENSE` |

## How the change is proved to be the only one

The build stage checks out the commit Ombi's v4.53.10 release was built from,
f1bdb60fa2444b1b78f40f8be625aff7aa246ff4, and builds `Ombi.Api.External` with the .NET SDK
8.0.421, which built the release, in the configuration and at the path the release's own
`Ombi.Api.External.pdb` records. That build is byte for byte the assembly inside the release's
executable, and the build fails where it is not. With the patch applied, the same build differs
from it only in that one string, where the field declares it and in each method the compiler
copied it into, and in the identifiers derived from the assembly's contents: its timestamp,
its module id and its debug id. Its other metadata, its references and every other method body
are the same. The
patched assembly is the same size as the release's, so it is written over it in place, and the
executable's bundle manifest is left as it is; the build fails unless the bytes it overwrites
are the release's assembly.

## How it is published

Every commit on `main` that changes what the image is built from builds `linux/amd64`
and `linux/arm64` under one index, tagged `main-<commit>`, and moves `lemonfiber-plugins/ombi`'s
pin to it on a pull request there. The release train never tags this repository:
`lemonfiber-plugins/ombi`'s release pins the image its `main` holds. The specification has the
details: [`30-repos/lemonfiber-ombi.md`](https://github.com/lemonfiber/spec/blob/main/30-repos/lemonfiber-ombi.md).

## Contributing and security

Read the [contributing guide](https://github.com/lemonfiber/spec/blob/main/50-governance/contributing.md)
before opening a pull request. Report a vulnerability as the
[security policy](https://github.com/lemonfiber/.github/blob/main/SECURITY.md)
describes, not in a public issue.

## Licence

Ombi is under the [GNU General Public License, version 2 only](LICENSE), and so is this
repository and the image it builds: the patch is a modification of Ombi. A contribution
here ships under that licence.
