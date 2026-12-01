"""A C++ library exposed to Python via pybind11.

Importing the package also imports :mod:`core_lib.logger`, which routes
C++ log messages to the standard :mod:`logging` module.
"""

from core_lib import example, logger, math
from core_lib._core import __version__

__all__ = ["__version__", "example", "logger", "math"]
