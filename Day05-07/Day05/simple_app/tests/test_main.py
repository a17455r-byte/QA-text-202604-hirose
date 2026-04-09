"""
main モジュールの計算関数を pytest で検証する。
"""

import pytest

# テスト対象はプロジェクト直下の main を想定（simple_app をカレントにした実行）
import main


class TestAdd:
    """add のテスト"""

    def test_integers(self):
        assert main.add(2, 3) == 5.0

    def test_floats(self):
        assert main.add(1.5, 2.5) == 4.0


class TestSubtract:
    """subtract のテスト"""

    def test_positive_result(self):
        assert main.subtract(10, 3) == 7.0

    def test_negative_result(self):
        assert main.subtract(3, 10) == -7.0


class TestMultiply:
    """multiply のテスト"""

    def test_basic(self):
        assert main.multiply(4, 5) == 20.0


class TestDivide:
    """divide のテスト"""

    def test_basic(self):
        assert main.divide(10, 2) == 5.0

    def test_zero_divisor_raises(self):
        with pytest.raises(ZeroDivisionError, match="0 で割る"):
            main.divide(1, 0)


class TestInvalidInput:
    """数値以外を渡したときの挙動"""

    def test_add_with_string_raises(self):
        with pytest.raises(TypeError, match="数値"):
            main.add("1", 2)
