"""
Compiled C++ core of the core_lib package.
"""

from __future__ import annotations
from . import logger
from . import math
from . import example

__all__: list[str] = ["example", "logger", "math"]
__version__: str = "0.1.0"
