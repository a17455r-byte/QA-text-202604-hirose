"""
簡単な計算アプリのメインモジュール。
四則演算と、対話的なデモ用のエントリポイントを提供する。
"""

from utils import ensure_number


def add(a, b) -> float:
    """a と b を足した結果を返す。"""
    return ensure_number(a, "a") + ensure_number(b, "b")


def subtract(a, b) -> float:
    """a から b を引いた結果を返す。"""
    return ensure_number(a, "a") - ensure_number(b, "b")


def multiply(a, b) -> float:
    """a と b を掛けた結果を返す。"""
    return ensure_number(a, "a") * ensure_number(b, "b")


def divide(a, b) -> float:
    """
    a を b で割った結果を返す。

    Raises:
        ZeroDivisionError: b が 0 のとき
    """
    a_f = ensure_number(a, "a")
    b_f = ensure_number(b, "b")
    if b_f == 0:
        raise ZeroDivisionError("0 で割ることはできません")
    return a_f / b_f


def main() -> None:
    """サンプルとして、固定の数で計算結果を表示する。"""
    x, y = 10, 3
    print("簡単な計算アプリ（デモ）")
    print(f"  {x} + {y} = {add(x, y)}")
    print(f"  {x} - {y} = {subtract(x, y)}")
    print(f"  {x} * {y} = {multiply(x, y)}")
    print(f"  {x} / {y} = {divide(x, y)}")


if __name__ == "__main__":
    main()
