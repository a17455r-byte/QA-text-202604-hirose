"""
utils モジュールの文字列系・数値検証まわりを pytest で検証する。
"""

import pytest

import utils


class TestToUppercase:
    """to_uppercase のテスト"""

    def test_ascii_lower_to_upper(self):
        assert utils.to_uppercase("hello") == "HELLO"

    def test_mixed_case(self):
        assert utils.to_uppercase("HeLLo") == "HELLO"

    def test_empty_string(self):
        assert utils.to_uppercase("") == ""

    def test_non_str_raises(self):
        with pytest.raises(TypeError, match="str"):
            utils.to_uppercase(123)


class TestToLowercase:
    """to_lowercase のテスト"""

    def test_ascii_upper_to_lower(self):
        assert utils.to_lowercase("WORLD") == "world"

    def test_mixed_case(self):
        assert utils.to_lowercase("PyThOn") == "python"

    def test_empty_string(self):
        assert utils.to_lowercase("") == ""

    def test_non_str_raises(self):
        with pytest.raises(TypeError, match="str"):
            utils.to_lowercase(None)


class TestReverseString:
    """reverse_string のテスト"""

    def test_basic(self):
        assert utils.reverse_string("abc") == "cba"

    def test_empty(self):
        assert utils.reverse_string("") == ""

    def test_single_char(self):
        assert utils.reverse_string("x") == "x"

    def test_japanese(self):
        assert utils.reverse_string("あいう") == "ういあ"

    def test_non_str_raises(self):
        with pytest.raises(TypeError, match="str"):
            utils.reverse_string(["a", "b"])
