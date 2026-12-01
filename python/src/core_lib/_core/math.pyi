"""
Arithmetic
"""

from __future__ import annotations
import typing

__all__: list[str] = ["add", "divide", "multiply", "subtract"]

def add(
    a: typing.SupportsFloat | typing.SupportsIndex, b: typing.SupportsFloat | typing.SupportsIndex
) -> float: ...
def divide(
    a: typing.SupportsFloat | typing.SupportsIndex, b: typing.SupportsFloat | typing.SupportsIndex
) -> float: ...
def multiply(
    a: typing.SupportsFloat | typing.SupportsIndex, b: typing.SupportsFloat | typing.SupportsIndex
) -> float: ...
def subtract(
    a: typing.SupportsFloat | typing.SupportsIndex, b: typing.SupportsFloat | typing.SupportsIndex
) -> float: ...
