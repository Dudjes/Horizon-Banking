cmake_minimum_required(VERSION 3.16)
project(Horizon_Banking LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find the required Qt6 modules
find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick Qml Sql)

# Standard Qt setup for CMake
qt_standard_project_setup()

# Add your executable and include your .cpp and .h files
qt_add_resources(RESOURCES resources.qrc)

qt_add_executable(Horizon_Banking
    main.cpp
    DatabaseManager.cpp
    DatabaseManager.h
    accountcreationcontroller.cpp
    accountcreationcontroller.h
    ${RESOURCES}
)

# Copy the built .so to the folder androiddeployqt expects
add_custom_command(TARGET Horizon_Banking POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory
        ${CMAKE_CURRENT_BINARY_DIR}/android-build-Horizon_Banking/libs/arm64-v8a
    COMMAND ${CMAKE_COMMAND} -E copy
        $<TARGET_FILE:Horizon_Banking>
        ${CMAKE_CURRENT_BINARY_DIR}/android-build-Horizon_Banking/libs/arm64-v8a/
)


# Link the required Qt libraries
target_link_libraries(Horizon_Banking
    PRIVATE Qt6::Core Qt6::Gui Qt6::Quick Qt6::Qml Qt6::Sql
)

# ===== ADD THIS SECTION FOR ANDROID =====
if(ANDROID)
    set_property(TARGET Horizon_Banking APPEND PROPERTY
        QT_ANDROID_PACKAGE_SOURCE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/android
    )

    # Optional: Set Android specific properties
    set_property(TARGET Horizon_Banking PROPERTY
        QT_ANDROID_MIN_SDK_VERSION 23
    )
    set_property(TARGET Horizon_Banking PROPERTY
        QT_ANDROID_TARGET_SDK_VERSION 33
    )
endif()
