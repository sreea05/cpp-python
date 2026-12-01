#include <optional>
#include <utility>

#include <core_lib/logger.hpp>
#include <pybind11/functional.h>
#include <pybind11/stl.h>

#include "bindings.hpp"

void add_logger(py::module_& parent)
{
    const py::module_ logger = parent.def_submodule("logger", "Logger");

    // Register the enum before any function that uses it, so their signatures
    // name the Python type rather than the raw C++ type.
    py::enum_<core::logger::level>(logger, "level")
        .value("TRACE", core::logger::level::TRACE)
        .value("DEBUG", core::logger::level::DEBUG)
        .value("INFO", core::logger::level::INFO)
        .value("WARN", core::logger::level::WARN)
        .value("ERR", core::logger::level::ERR)
        .value("CRITICAL", core::logger::level::CRITICAL)
        .value("OFF", core::logger::level::OFF);

    py::class_<core::logger>(logger, "logger")
        .def_static("get", &core::logger::get, py::return_value_policy::reference)
        .def("set_level", &core::logger::set_level, py::arg("log_level"))
        .def("get_level", &core::logger::get_level)
        // pybind11 acquires the GIL whenever the C++ side invokes the callback.
        // std::optional makes the signature (and stubs) accept None.
        .def(
            "set_callback",
            [](core::logger& self, std::optional<core::logger::callback> cb)
            {
                self.set_callback(std::move(cb).value_or(core::logger::callback {}));
            },
            py::arg("callback")
        )
        .def("flush", &core::logger::flush)
        .def("trace", &core::logger::trace, py::arg("msg"))
        .def("debug", &core::logger::debug, py::arg("msg"))
        .def("info", &core::logger::info, py::arg("msg"))
        .def("warn", &core::logger::warn, py::arg("msg"))
        .def("error", &core::logger::error, py::arg("msg"))
        .def("critical", &core::logger::critical, py::arg("msg"));

    // The C++ logger is a static that outlives the interpreter. Drop any Python
    // callback before finalisation so it is not destroyed without the GIL.
    py::module_::import("atexit").attr("register")(py::cpp_function(
        []
        {
            core::logger::get().set_callback({});
        }
    ));
}
