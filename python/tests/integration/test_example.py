"""Integration tests for core_lib.example."""

import numpy as np

import core_lib.example


def test_chain_scale_operations() -> None:
    mat = np.array([[1, 2], [3, 4]], dtype=np.float64)
    scaled_twice = core_lib.example.scale_matrix(core_lib.example.scale_matrix(mat, 2), 3)
    scaled_once = core_lib.example.scale_matrix(mat, 6)
    np.testing.assert_array_almost_equal(scaled_twice, scaled_once)


def test_scale_by_zero_produces_zero_matrix() -> None:
    mat = np.array([[1, 2, 3], [4, 5, 6], [7, 8, 9]], dtype=np.float64)
    result = core_lib.example.scale_matrix(mat, 0)
    np.testing.assert_array_almost_equal(result, np.zeros((3, 3)))


def test_scale_by_one_preserves_matrix() -> None:
    mat = np.array([[1.5, 2.5, 3.5], [4.5, 5.5, 6.5]], dtype=np.float64)
    result = core_lib.example.scale_matrix(mat, 1)
    np.testing.assert_array_almost_equal(result, mat)
