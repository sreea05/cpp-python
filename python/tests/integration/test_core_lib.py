"""Integration tests for the core_lib package."""

import core_lib


def test_core_not_directly_importable_as_public() -> None:
    """Verify _core is private (not in __all__)."""
    assert "_core" not in core_lib.__all__
