# dux-qml-common in Loom's own engine: every file of it loads, and a page of its widgets shows without a warning.
find_package(Qt6 REQUIRED COMPONENTS Test Quick)
qt_add_executable(tst_dux tst_dux.cpp)
qt_add_resources(tst_dux "tst_dux_qml" PREFIX "/tst" FILES Gallery.qml)
target_link_libraries(tst_dux PRIVATE loom_dux Qt6::Test Qt6::Quick)
add_test(NAME tst_dux COMMAND tst_dux)
set_tests_properties(tst_dux PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1")
