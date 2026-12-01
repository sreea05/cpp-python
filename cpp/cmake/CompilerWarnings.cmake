# Interface target carrying the project's compiler warning flags (GCC/Clang).
# Link it PRIVATE to first-party targets only, so the flags never propagate to
# consumers of the library.

option(CORE_WARNINGS_AS_ERRORS "Treat compiler warnings as errors" OFF)

add_library(core_warnings INTERFACE)

target_compile_options(core_warnings INTERFACE
    -Wall
    -Wextra
    -Wpedantic
    -Wshadow
    -Wconversion
    -Wsign-conversion
    -Wold-style-cast
    -Wcast-align
    -Wnon-virtual-dtor
    -Woverloaded-virtual
    -Wnull-dereference
    -Wdouble-promotion
    -Wformat=2
    -Wimplicit-fallthrough
    $<$<BOOL:${CORE_WARNINGS_AS_ERRORS}>:-Werror>
)
