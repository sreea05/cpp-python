add_library(core_lib STATIC
    src/core_lib.cpp
    src/example.cpp
    src/logger.cpp
)

find_package(Eigen3 CONFIG REQUIRED)
target_link_libraries(core_lib PUBLIC Eigen3::Eigen)

find_package(spdlog CONFIG REQUIRED)
target_link_libraries(core_lib PRIVATE spdlog::spdlog $<BUILD_INTERFACE:core_warnings>)

configure_file(
    inc/core_lib/version.hpp.in
    ${CMAKE_CURRENT_BINARY_DIR}/generated/core_lib/version.hpp
    @ONLY
)

target_include_directories(core_lib PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/inc>
    $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}/generated>
    $<INSTALL_INTERFACE:inc>
)

target_compile_features(core_lib PUBLIC cxx_std_20)
set_target_properties(core_lib PROPERTIES POSITION_INDEPENDENT_CODE ON)

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()
