#include <core_lib/core_lib.hpp>

#include "bindings.hpp"

void add_math(py::module_& parent)
{
    py::module_ math = parent.def_submodule("math", "Arithmetic");
    math.def("add", &core::add, py::arg("a"), py::arg("b"));
    math.def("subtract", &core::subtract, py::arg("a"), py::arg("b"));
    math.def("multiply", &core::multiply, py::arg("a"), py::arg("b"));
    math.def("divide", &core::divide, py::arg("a"), py::arg("b"));
}
