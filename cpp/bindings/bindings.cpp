#include <pybind11/pybind11.h>

#include "core_lib/core_lib.hpp"

namespace py = pybind11;

PYBIND11_MODULE(_core, m)
{
    m.doc() = "Test";
    py::module math = m.def_submodule("math", "math module");
    math.def("add", &core::add);
    math.def("subtract", &core::subtract);
    math.def("multiply", &core::multiply);
    math.def("divide", &core::divide);
}
