# Minimal downstream project verifying the installed CMake package works:
#   find_package(core_lib) + link core_lib::core_lib.
cmake_minimum_required(VERSION 3.20)
project(core_lib_test_package CXX)

find_package(core_lib 0 CONFIG REQUIRED)

add_executable(test_package main.cpp)
target_link_libraries(test_package PRIVATE core_lib::core_lib)
