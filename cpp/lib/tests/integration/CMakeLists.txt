add_executable(integration_tests
    test_core_lib_integration.cpp
    test_example.cpp
)

target_link_libraries(integration_tests
    PRIVATE
        core_lib
        core_warnings
        GTest::gtest
        GTest::gtest_main
)

gtest_discover_tests(integration_tests
    DISCOVERY_MODE PRE_TEST
    PROPERTIES LABELS integration
)
