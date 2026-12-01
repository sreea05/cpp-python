#include <string>

#include <core_lib/version.hpp>
#include <pybind11/pybind11.h>

#include "bindings.hpp"

PYBIND11_MODULE(_core, m)
{
    m.doc() = "Compiled C++ core of the core_lib package.";
    m.attr("__version__") = std::string(core::version);
    add_logger(m);
    add_math(m);
    add_example(m);
}
