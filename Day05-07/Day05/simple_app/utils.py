"""
数値の検証・文字列の操作など、アプリ全体で使う小さな補助関数をまとめたモジュール。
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


def ensure_str(value, name: str = "値") -> str:
    """
    値が str でなければ TypeError を出す。

    Args:
        value: 検証する値
        name: エラーメッセージ用の名前

    Returns:
        そのままの文字列

    Raises:
        TypeError: str でない場合
    """
    if not isinstance(value, str):
        raise TypeError(f"{name} は str である必要があります: {value!r}")
    return value


def to_uppercase(text: str) -> str:
    """文字列をすべて大文字に変換して返す。"""
    return ensure_str(text, "text").upper()


def to_lowercase(text: str) -> str:
    """文字列をすべて小文字に変換して返す。"""
    return ensure_str(text, "text").lower()


def reverse_string(text: str) -> str:
    """文字列の文字順を逆にして返す（先頭が末尾になる）。"""
    return ensure_str(text, "text")[::-1]
