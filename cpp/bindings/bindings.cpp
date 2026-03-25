#include <pybind11/pybind11.h>

#include "core_lib/core_lib.hpp"

namespace py = pybind11;

PYBIND11_MODULE(_core, m)
{
    m.doc() = "C++ core library extension exposed via pybind11";

    m.def("add", &core_lib::add, py::arg("a"), py::arg("b"), "Return the sum of a and b.");
    m.def("subtract", &core_lib::subtract, py::arg("a"), py::arg("b"), "Return the difference of a and b.");
    m.def("multiply", &core_lib::multiply, py::arg("a"), py::arg("b"), "Return the product of a and b.");
    m.def(
        "divide",
        &core_lib::divide,
        py::arg("a"),
        py::arg("b"),
        "Return the quotient of a divided by b. "
        "Raises ValueError (from C++ std::invalid_argument) if b is exactly zero."
    );
}
