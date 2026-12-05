# Third-party notices

Elementa itself is released under the MIT License (see `LICENSE`).
It includes or depends on the following third-party material.

## Icons - Lucide (ISC) and Feather (MIT)

The interface uses SVG icon shapes from the Lucide icon set (https://lucide.dev),
as published under https://lucide.dev/license. Two icons used by Elementa (`x` and
`x-circle`) are listed by Lucide as derived from the Feather project and are
covered by the additional MIT notice below.

### Lucide - ISC License

Copyright (c) 2026 Lucide Icons and Contributors

Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH
REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY
AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM
LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
PERFORMANCE OF THIS SOFTWARE.

### Feather - MIT License (for the Feather-derived icons)

Copyright (c) 2013-present Cole Bemis

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

The GitHub and Telegram buttons only link to the maintainer's profiles. The
GitHub name and logo are trademarks of GitHub, Inc.; Telegram is a trademark of
its owner. Neither company endorses Elementa.

## Application framework and Rust libraries

Elementa is built with Tauri (https://tauri.app) and the Tauri opener plugin.
Both are published under "Apache-2.0 OR MIT" (copyright The Tauri Programme
within The Commons Conservancy). Their many transitive Rust dependencies are
listed, with full license texts, in `THIRD_PARTY_LICENSES.html`, which is
generated from `Cargo.lock` by `cargo about` and included in every release ZIP.

## Fonts

Elementa asks for the Inter, Geist, IBM Plex Sans, Vazirmatn, Noto Sans Arabic and
Noto Naskh Arabic font families from Google Fonts when the computer is online.
No font files are included in this repository or in the release ZIP; each font
remains under the license chosen by its own project. Offline, Elementa falls back
to Segoe UI / Tahoma.

## Microsoft WebView2 Runtime

Not included. Elementa uses the WebView2 Runtime that is installed on the user's
Windows PC; Microsoft's own license terms apply to it.

## Element data

TODO (maintainer): name the reference(s) the element property table was
compiled from before the first public release, and add any attribution their
license requires.
