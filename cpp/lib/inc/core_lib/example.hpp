#pragma once

#include <Eigen/Dense>

#include "core_lib/math/types.hpp"

/**
 * @brief Example arithmetic operations on @ref core::math::matrix types.
 *
 * Demonstrates basic double-precision matrix operations using the type aliases
 * defined in @ref core::math.
 */
namespace core::example
{
    /**
     * @brief Scales every element of a matrix by a scalar factor.
     * @ingroup core_functions
     *
     * @param mat   The matrix to scale, as a read-only view (not copied).
     * @param scale The scalar value by which each element of @p mat is multiplied.
     * @return      A new @ref core::math::matrix whose elements equal those of @p mat
     *              multiplied by @p scale.
     */
    core::math::matrix scale_matrix(const core::math::matrix_cref& mat, double scale);
} // namespace core::example
