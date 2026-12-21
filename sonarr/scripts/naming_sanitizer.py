"""Strict, filesystem-friendly naming helpers for Sonarr.

Only ASCII letters, digits, underscores, and dashes are allowed in name
components. A filename's final extension is preserved with its leading dot.
"""

from __future__ import annotations

import os
import re
import unicodedata

_TRANSLITERATION = str.maketrans(
    {
        "Æ": "AE",
        "æ": "ae",
        "Œ": "OE",
        "œ": "oe",
        "ß": "ss",
        "ẞ": "SS",
        "Ø": "O",
        "ø": "o",
        "Đ": "D",
        "đ": "d",
        "Ð": "D",
        "ð": "d",
        "Ł": "L",
        "ł": "l",
        "Þ": "Th",
        "þ": "th",
        "Ħ": "H",
        "ħ": "h",
        "ı": "i",
        "Ŋ": "N",
        "ŋ": "n",
    }
)


def transliterate(value: str) -> str:
    """Convert Unicode text to ASCII, including non-decomposing letters."""
    value = value.replace("&", " and ")
    value = value.translate(_TRANSLITERATION)
    normalized = unicodedata.normalize("NFKD", value)
    return "".join(char for char in normalized if not unicodedata.combining(char)).encode(
        "ascii", "ignore"
    ).decode("ascii")


def sanitize_stem(value: str) -> str:
    """Return a strict ASCII stem without spaces, accents, or punctuation."""
    value = transliterate(value)
    # Apostrophes are removed rather than replaced so "Title's" -> "Titles".
    value = re.sub(r"['’`´]", "", value)
    value = re.sub(r"\s*-\s*", "-", value)
    value = re.sub(r"[^A-Za-z0-9_-]+", "_", value)
    value = re.sub(r"_+", "_", value)
    value = re.sub(r"_+-", "-", value)
    value = re.sub(r"-_+", "-", value)
    value = re.sub(r"-{2,}", "-", value)
    value = value.strip("_-")
    return value or "untitled"


def sanitize_filename(value: str) -> str:
    """Sanitize a filename while preserving its final alphanumeric extension."""
    stem, extension = os.path.splitext(value)
    clean_stem = sanitize_stem(stem)
    clean_extension = re.sub(r"[^A-Za-z0-9]", "", extension[1:] if extension else "")
    return f"{clean_stem}.{clean_extension}" if clean_extension else clean_stem


def sanitize_relative_path(value: str) -> str:
    """Sanitize a relative path and reject traversal or absolute-path input."""
    normalized = value.replace("\\", "/").strip()
    if normalized.startswith("/") or re.match(r"^[A-Za-z]:", normalized):
        raise ValueError(f"Absolute paths are not allowed: {value!r}")

    parts = [part for part in normalized.split("/") if part not in ("", ".")]
    if not parts or any(part == ".." for part in parts):
        raise ValueError(f"Unsafe relative path: {value!r}")

    clean_parts = [sanitize_stem(part) for part in parts[:-1]]
    clean_parts.append(sanitize_filename(parts[-1]))
    return "/".join(clean_parts)


def series_folder_name(series: dict) -> str:
    """Build Title_With_Underscores-Year-tvdb_ID for a Sonarr series."""
    groups = [sanitize_stem(series["title"])]
    year = int(series.get("year") or 0)
    if year:
        groups.append(str(year))
    tvdb_id = int(series.get("tvdbId") or 0)
    if tvdb_id:
        groups.append(f"tvdb_{tvdb_id}")
    return "-".join(groups)


def literal_rename_format(relative_path: str) -> tuple[str, str]:
    """Return (native format, scene name) for a strict per-file rename.

    Sonarr validates that episode formats contain a numbering or Original Title
    token. Using Original Title lets the native rename command apply our strict
    scene name while preserving the existing file extension.
    """
    clean_path = sanitize_relative_path(relative_path)
    parent, filename = os.path.split(clean_path)
    stem, _ = os.path.splitext(filename)
    native_format = f"{parent}/{{Original_Title}}" if parent else "{Original_Title}"
    return native_format, stem
