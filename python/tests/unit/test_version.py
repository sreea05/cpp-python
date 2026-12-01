"""Tests for the package version."""

import re

import core_lib


def test_version_is_semver() -> None:
    assert re.fullmatch(r"\d+\.\d+\.\d+", core_lib.__version__)
