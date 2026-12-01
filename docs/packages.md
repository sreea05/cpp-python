# Packages

How to build the library as a package and use it from another project.
Packages are built locally only; nothing is published to PyPI or anywhere
else.

| Package | Command | Output |
|---------|---------|--------|
| Python wheel for this machine | `just py-package` | `python/dist/` |
| C++ zip for another CMake project | `just cpp-package` | `cpp/dist/core_lib-<version>-linux-<arch>.zip` |

## Python

The package supports CPython 3.12–3.14, but each wheel is for one Python
version. `just py-package` builds one for `python/.venv`'s version (3.13), and
it works on this machine and on Linux systems at least as new. Install it into
any environment with that Python version:

```bash
just py-package
pip install python/dist/core_lib-*.whl
```

The wheel is built with the development environment (`python/.venv`), so
pybind11, CMake and the other build tools are the versions `uv.lock` pins,
the same ones the tests and type stubs use.

Functions take C-contiguous `float64` numpy arrays (numpy's default) and
reject anything else, because matrices pass between Python and C++ without
being copied.

## C++

`just cpp-package` builds a zip for another CMake project: core_lib's
headers, its static library in Release and Debug builds
(`libcore_lib.a`, `libcore_libd.a`) and its CMake config, in one
folder. Give the zip to whoever needs it; `USAGE.txt` inside repeats the
steps below.

**The other project provides the dependencies**, as is usual for C++
libraries: Eigen, spdlog and fmt, at exactly the versions core_lib was
built against (`USAGE.txt` lists them, with the vcpkg baseline that gives
them). core_lib is a static library whose public API uses Eigen types,
so other versions could compile but misbehave; its CMake config therefore
asks for the exact versions, and a mismatch fails when the other project
runs CMake.

To use the zip, unzip it anywhere, add the unzipped folder to
`CMAKE_PREFIX_PATH` (for example
`-DCMAKE_PREFIX_PATH=/path/to/core_lib-0.1.0-linux-x86_64`), then:

```cmake
find_package(core_lib CONFIG REQUIRED)
target_link_libraries(my_app PRIVATE core_lib::core_lib)
```

CMake uses the Debug library for Debug builds and the Release library for
the others. The other project needs C++20, the same Linux architecture, and a
GCC or Clang whose standard library is the same as or newer than the one the
zip was built with (`USAGE.txt` names it).

**How it is built:** `just cpp-package` uses the `package` preset in
`cpp/CMakePresets.json` to build the library alone (no tests, no Python
module, no coverage) in Release and Debug, in one multi-config build folder,
and zips both with CPack (`cpp/cmake/Packaging.cmake`). Then it checks the
zip by building `cpp/test_package/` against the unzipped files, in Release and
in Debug.
