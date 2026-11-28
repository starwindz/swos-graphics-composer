# Third-party code

`platform/window.*`, `platform/slint_gl_platform.*` and `platform/gl_core33.*` are taken from the SWOS United DLC Manager project
(commit 19f18af), which is licensed under the GNU GPL version 3
(`LICENSE.GPL-3.0`). A program that includes them is subject to that licence when
distributed.

Slint (third_party/slint) and SDL3 (third_party/SDL3) are fetched by
`scripts/fetch_deps.ps1` and carry their own licences.

The copied files have been modified here: ported from SDL2 to SDL3.

`app/ui/icons/*.svg` are from Tabler Icons 3.19.0 (MIT licence,
`app/ui/icons/LICENSE-tabler.txt`). `app/ui/images/game/` holds icons converted
from `sprite-analysis/icons/` of the original program.
