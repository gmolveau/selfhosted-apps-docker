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

## Custom formats

Only the following seven custom formats have non-zero scores in this profile. All other custom-format scores are `0`.

### Size Limit - 720p (>3 GB)

- **ID:** `130`
- **Score:** `-999999`
- **Matching rule:** resolution is 720p and size is outside the 0–3 GB range

### Size Limit - 1080p (>8 GB)

- **ID:** `131`
- **Score:** `-999999`
- **Matching rule:** resolution is 1080p and size is outside the 0–8 GB range

### Size Limit - 2160p (>20 GB)

- **ID:** `132`
- **Score:** `-999999`
- **Matching rule:** resolution is 2160p and size is outside the 0–20 GB range

### Language - Explicit French

- **ID:** `133`
- **Score:** `+1000`
- **Release-title regex:** `\b(VFF|VF2|TRUEFRENCH)\b`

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

- The size limits are enforced through this profile's custom-format scores, not through global Radarr quality definitions. A release exactly at the limit is allowed; a larger release receives the rejecting score.
- Positive bonuses can stack. For example, a release matching both an explicit French tag and `MULTi` receives both bonuses.
- Explicit French tags rank above `MULTi` alone. `MULTi` does not guarantee that French audio is included.
- x265/HEVC and freeleech are preferences, not requirements.
- Freeleech detection only works when the indexer exposes the full-freeleech flag. Halfleech and partial-freeleech flags are not included.
- Automatic upgrades are disabled, so assigning this profile does not by itself permit Radarr to replace existing files through profile upgrades.

## Lexicon

- **Quality profile:** a Radarr configuration defining which release qualities are allowed and how custom-format scores affect release selection.
- **Custom format:** a rule that matches release properties such as its title, resolution, size, or indexer flags.
- **Score:** points added or removed when Radarr ranks matching releases. In this profile, a large negative score rejects oversized releases.
- **Cutoff:** the quality or score at which Radarr stops seeking a better release. Automatic upgrades are disabled in this profile.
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
