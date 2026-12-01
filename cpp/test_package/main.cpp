#include <iostream>

#include <core_lib/example.hpp>
#include <core_lib/logger.hpp>
#include <core_lib/version.hpp>

int main()
{
    core::logger::get().set_level(core::logger::level::INFO);
    core::logger::get().info("test_package linked against core_lib");

    const core::math::matrix result = core::example::scale_matrix(core::math::matrix::Identity(2, 2), 3.0);
    std::cout << "core_lib " << core::version << ": trace = " << result.trace() << '\n';
    return result.trace() == 6.0 ? 0 : 1;
}
