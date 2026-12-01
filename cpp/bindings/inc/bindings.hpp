#pragma once

#include <pybind11/pybind11.h>

namespace py = pybind11;

// Each function adds one submodule to core_lib._core; src/main.cpp calls
// them all.

void add_example(py::module_& parent);
void add_logger(py::module_& parent);
void add_math(py::module_& parent);
