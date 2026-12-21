import unittest

from naming_sanitizer import (
    literal_rename_format,
    sanitize_filename,
    sanitize_relative_path,
    sanitize_stem,
    series_folder_name,
    transliterate,
)


class NamingSanitizerTests(unittest.TestCase):
    def test_transliterates_accents_and_special_letters(self):
        self.assertEqual(transliterate("Épisode Œuf à Noël"), "Episode OEuf a Noel")
        self.assertEqual(transliterate("Ærø Łódź Straße"), "AEro Lodz Strasse")

    def test_removes_apostrophes_without_splitting_words(self):
        self.assertEqual(sanitize_stem("The Series Title's!"), "The_Series_Titles")

    def test_replaces_punctuation_and_collapses_separators(self):
        self.assertEqual(
            sanitize_stem("Fullmetal Alchemist: Brotherhood"),
            "Fullmetal_Alchemist_Brotherhood",
        )
        self.assertEqual(sanitize_stem("One  --  Two___Three"), "One-Two_Three")

    def test_preserves_only_the_final_extension_dot(self):
        self.assertEqual(
            sanitize_filename("Episode.Title.2020.FINAL.mkv"),
            "Episode_Title_2020_FINAL.mkv",
        )
        self.assertEqual(sanitize_filename("Episode_title"), "Episode_title")

    def test_sanitizes_relative_paths(self):
        self.assertEqual(
            sanitize_relative_path("Season 01/Épisode 01! [1080p].mkv"),
            "Season_01/Episode_01_1080p.mkv",
        )

    def test_rejects_absolute_and_traversal_paths(self):
        for path in ("/absolute/path.mkv", "../outside.mkv", "Season/../../outside.mkv"):
            with self.subTest(path=path), self.assertRaises(ValueError):
                sanitize_relative_path(path)

    def test_builds_series_folder_with_tvdb_id(self):
        self.assertEqual(
            series_folder_name({"title": "Asterix & Obelix: The Big Fight", "year": 2025, "tvdbId": 400716}),
            "Asterix_and_Obelix_The_Big_Fight-2025-tvdb_400716",
        )

    def test_literal_rename_format_uses_original_title_token(self):
        native_format, scene_name = literal_rename_format(
            "Season_01/Episode_01-WEBDL-1080p-x264.mkv"
        )
        self.assertEqual(native_format, "Season_01/{Original_Title}")
        self.assertEqual(scene_name, "Episode_01-WEBDL-1080p-x264")


if __name__ == "__main__":
    unittest.main()
