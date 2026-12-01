"""A C++ library exposed to Python via pybind11."""

from core_lib import example, math
from core_lib._core import __version__

__all__ = ["__version__", "example", "math"]
