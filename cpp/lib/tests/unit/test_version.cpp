#include <string>

#include <gtest/gtest.h>

#include "core_lib/version.hpp"

TEST(version, string_matches_components)
{
    const std::string expected = std::to_string(core::version_major) + "." + std::to_string(core::version_minor) + "." +
                                 std::to_string(core::version_patch);
    EXPECT_EQ(core::version, expected);
}
