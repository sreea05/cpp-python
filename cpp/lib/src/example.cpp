#include "core_lib/example.hpp"

namespace core::example
{
    core::math::matrix scale_matrix(const core::math::matrix_cref& mat, const double scale)
    {
        core::math::matrix result = mat * scale;
        return result;
    }
} // namespace core::example
