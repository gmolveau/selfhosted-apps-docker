# WEB FR Efficient quality profile

Reference for the quality profile currently configured in Radarr. This document is for information; it is not an automatic synchronization or import file.

Last checked against Radarr: 2026-12-21.

## Profile settings

- **Name:** `WEB FR Efficient`
- **Radarr profile ID:** `8` (instance-specific)
- **Allowed qualities:** `WEBDL-720p`, `WEBRip-720p`, `WEBDL-1080p`, `WEBRip-1080p`, `WEBDL-2160p`, `WEBRip-2160p`
- **Excluded sources:** Blu-ray, remuxes, full discs, HDTV, and all other non-WEB sources
- **Cutoff:** `WEB 2160p` quality group (`1003`)
- **Automatic upgrades:** disabled
- **Language:** `Any`
- **Minimum custom-format score:** `0`
- **Cutoff custom-format score:** `0`
- **Minimum upgrade custom-format score:** `1`

## Runtime-aware size limits

Radarr quality definitions use the movie's runtime to calculate the allowed release size. The following values are in **MB/min** and apply to both WEB-DL and WEBRip at each resolution:

- **720p:** minimum `8`, preferred `15`, maximum `25`
- **1080p:** minimum `20`, preferred `40`, maximum `67`
- **2160p:** minimum `45`, preferred `90`, maximum `167`

These runtime-aware limits replace the former fixed per-movie caps of 3/8/20 GB and their custom formats. Quality definitions are global in Radarr, but this is currently the only quality profile.

## Custom formats

Only the following five custom formats have non-zero scores in this profile. All other custom-format scores are `0`.

### Language - Explicit French

- **ID:** `133`
- **Score:** `+1000`
- **Release-title regex:** `\b(VFF|VF2|TRUEFRENCH)\b`

### Language - French (Parsed)

- **ID:** `137`
- **Score:** `+1000`
- **Matching rule:** Radarr parses French (language ID `2`) in the release languages

### Language - MULTi

- **ID:** `134`
- **Score:** `+400`
- **Release-title regex:** `\bMULTi\b`

### Codec - x265 HEVC

- **ID:** `135`
- **Score:** `+300`
- **Release-title regex:** `([xh][ ._-]?265|\bHEVC(\b|\d))`

### FreeLeech

- **ID:** `136`
- **Score:** `+200`
- **Matching rule:** indexer flag `1` (full freeleech) is present

The custom-format IDs are instance-specific. Release-title regular expressions are case-insensitive.

## Behavior notes

- Positive bonuses can stack. For example, parsed French and an explicit French title tag each contribute `+1000`.
- Explicit French tags and parsed French each rank above `MULTi` alone. `MULTi` does not guarantee that French audio is included.
- x265/HEVC and freeleech are preferences, not requirements.
- Freeleech detection only works when the indexer exposes the full-freeleech flag. Halfleech and partial-freeleech flags are not included.
- Automatic upgrades are disabled, so assigning this profile does not by itself permit Radarr to replace existing files through profile upgrades.

## Lexicon

- **Quality profile:** a Radarr configuration defining which release qualities are allowed and how custom-format scores affect release selection.
- **Custom format:** a rule that matches release properties such as its title, resolution, size, or indexer flags.
- **Score:** points added or removed when Radarr ranks matching releases.
- **Cutoff:** the quality or score at which Radarr stops seeking a better release. Automatic upgrades are disabled in this profile.
- **MB/min:** megabytes per minute of movie runtime. Radarr multiplies this value by the runtime to calculate runtime-aware size limits.
- **Preferred size:** the runtime-adjusted size Radarr prefers within the allowed minimum and maximum range.
- **WEB-DL:** video downloaded from a streaming service. It is generally a direct capture of the service's downloadable stream.
- **WEBRip:** video ripped from a streaming service's playback and sometimes re-encoded.
- **720p / 1080p / 2160p:** video resolutions described by their approximate vertical pixel count. 2160p is commonly called 4K UHD.
- **MULTi:** a release tag indicating multiple audio languages. It does **not** guarantee that French is one of them.
- **VFF:** usually *Version Française Française*, a French audio version intended for France, often contrasted with a Quebec French version.
- **VF2:** usually *Version Française 2*, a second French audio version, often another dub. The exact content depends on the release.
- **TRUEFRENCH:** a tag generally used to claim an original French-language audio track rather than a dubbed one.
- **x265 / HEVC:** HEVC (H.265) is a video-compression standard; x265 is a common encoder for it. It can produce smaller files than H.264, but does not automatically mean better quality.
- **Freeleech:** a torrent promotion where downloading normally does not count against the user's ratio or download quota. Availability depends on the tracker.
- **Remux:** audio/video streams copied into a new container without re-encoding. Remuxes are often large and are excluded from this profile.
- **Full disc:** a complete disc copy, such as a Blu-ray folder structure or ISO. Full discs are excluded from this profile.

**Tag caveat:** `MULTi`, `VFF`, `VF2`, and `TRUEFRENCH` are release-name tags, not guaranteed audio metadata. Their exact use can vary between release groups, so check the release details or the downloaded file's actual audio tracks when French audio is essential.
