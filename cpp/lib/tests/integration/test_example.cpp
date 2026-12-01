#include <gtest/gtest.h>

#include "core_lib/example.hpp"
#include "core_lib/math/types.hpp"

TEST(example, chain_scale_operations)
{
    core::math::matrix mat(2, 2);
    // clang-format off
    mat << 1, 2,
           3, 4;
    // clang-format on

    // Scale by 2 then by 3 should equal a single scale by 6
    const core::math::matrix scaled_twice = core::example::scale_matrix(core::example::scale_matrix(mat, 2), 3);
    const core::math::matrix scaled_once = core::example::scale_matrix(mat, 6);

    EXPECT_TRUE(scaled_twice.isApprox(scaled_once));
}

TEST(example, scale_by_zero_produces_zero_matrix)
{
    core::math::matrix mat(3, 3);
    // clang-format off
    mat << 1, 2, 3,
           4, 5, 6,
           7, 8, 9;
    // clang-format on

    const core::math::matrix result = core::example::scale_matrix(mat, 0);

    EXPECT_TRUE(result.isZero());
}

TEST(example, scale_by_one_preserves_matrix)
{
    core::math::matrix mat(2, 3);
    // clang-format off
    mat << 1.5, 2.5, 3.5,
           4.5, 5.5, 6.5;
    // clang-format on

    const core::math::matrix result = core::example::scale_matrix(mat, 1);

    EXPECT_TRUE(result.isApprox(mat));
}
