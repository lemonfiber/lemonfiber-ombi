# What this image changes in Ombi

This image is Ombi v4.53.10 as `lscr.io/linuxserver/ombi:v4.53.10-ls281` ships it, with one
change: Ombi reaches The Movie Database at `https://api.themoviedb.org/3/` instead of
`http://api.themoviedb.org/3/`, so the key it sends there is not readable on the way.

The change is one line of `src/Ombi.Api.External/ExternalApis/TheMovieDb/TheMovieDbApi.cs`
in Ombi's source. `Ombi.Api.External.dll` is rebuilt from the commit Ombi's release was built
from, f1bdb60fa2444b1b78f40f8be625aff7aa246ff4, with the .NET SDK 8.0.421 that built the
release, and written over the same assembly inside Ombi's single-file executable,
`/app/ombi/Ombi`. Nothing else of Ombi differs: this notice and its licence are added beside
it.

The image starts Ombi itself, as uid and gid 1000 unless it is run as another user, rather than
through linuxserver.io's init as root, and lets whichever user runs it rewrite
`/app/ombi/ClientApp/dist/browser/index.html`, as Ombi does as it starts.

Changed on 2026-12-17. Ombi, and this modified version of it, is licensed under the GNU
General Public License, version 2 only: see `LICENSE` beside this file. Ombi's source is at
<https://github.com/Ombi-app/Ombi>, and the Dockerfile and the patch this image is built from
are at <https://github.com/lemonfiber/lemonfiber-ombi>.
