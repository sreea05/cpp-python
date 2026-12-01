add_library(core_lib STATIC
    src/example.cpp
    src/logger.cpp
)
add_library(core_lib::core_lib ALIAS core_lib)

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
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
)

target_compile_features(core_lib PUBLIC cxx_std_20)
set_target_properties(core_lib PROPERTIES
    POSITION_INDEPENDENT_CODE ON
    # libcore_libd.a, so the debug and release libraries can share one
    # package folder.
    DEBUG_POSTFIX d
)

# --- Install (component "dev"; wheel builds install only "python") ---
set(_core_cmake_dir "${CMAKE_INSTALL_LIBDIR}/cmake/core_lib")

install(TARGETS core_lib
    EXPORT core_lib_targets
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR} COMPONENT dev
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR} COMPONENT dev
    INCLUDES DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)
install(DIRECTORY inc/core_lib
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
    COMPONENT dev
    FILES_MATCHING
        PATTERN "*.hpp"
)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/generated/core_lib/version.hpp
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/core_lib
    COMPONENT dev
)
install(EXPORT core_lib_targets
    NAMESPACE core_lib::
    FILE core_libTargets.cmake
    DESTINATION ${_core_cmake_dir}
    COMPONENT dev
)

configure_package_config_file(
    ${PROJECT_SOURCE_DIR}/cmake/core_libConfig.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/core_libConfig.cmake
    INSTALL_DESTINATION ${_core_cmake_dir}
)
write_basic_package_version_file(
    ${CMAKE_CURRENT_BINARY_DIR}/core_libConfigVersion.cmake
    COMPATIBILITY SameMajorVersion
)
install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/core_libConfig.cmake
    ${CMAKE_CURRENT_BINARY_DIR}/core_libConfigVersion.cmake
    DESTINATION ${_core_cmake_dir}
    COMPONENT dev
)

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()

# The C++ package zip (the package preset). Here, not in the top-level
# CMakeLists.txt, because it needs the dependency versions found above.
if(CORE_PACKAGE)
    include(Packaging)
endif()
