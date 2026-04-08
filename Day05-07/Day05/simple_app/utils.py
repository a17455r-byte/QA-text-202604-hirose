"""
数値の検証など、アプリ全体で使う小さな補助関数をまとめたモジュール。
"""


def is_valid_number(value) -> bool:
    """
    引数が int または float として扱えるかどうかを返す。

    Args:
        value: 判定する値

    Returns:
        int / float なら True、それ以外は False
    """
    return isinstance(value, (int, float))


def ensure_number(value, name: str = "値") -> float:
    """
    数値でなければ TypeError を出し、int は float にそろえる。

    Args:
        value: 検証する値
        name: エラーメッセージ用の名前

    Returns:
        float に変換した値

    Raises:
        TypeError: 数値でない場合
    """
    if not is_valid_number(value):
        raise TypeError(f"{name} は数値（int または float）である必要があります: {value!r}")
    return float(value)
