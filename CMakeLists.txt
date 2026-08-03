cmake_minimum_required(VERSION 3.15)
project(TestImGuiMetal)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fobjc-arc -std=c++17 -O2")

set(IMGUI_DIR "${CMAKE_CURRENT_SOURCE_DIR}/ImGui")

set(SOURCES
    main.mm
    ${IMGUI_DIR}/imgui.cpp
    ${IMGUI_DIR}/imgui_draw.cpp
    ${IMGUI_DIR}/imgui_widgets.cpp
    ${IMGUI_DIR}/imgui_tables.cpp
    ${IMGUI_DIR}/backends/imgui_impl_metal.mm
)

add_library(TestImGuiMetal SHARED ${SOURCES})

target_include_directories(TestImGuiMetal PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${IMGUI_DIR}
    ${IMGUI_DIR}/backends
    ${IMGUI_DIR}/misc/stb
)

target_link_libraries(TestImGuiMetal
    "-framework Foundation"
    "-framework UIKit"
    "-framework Metal"
    "-framework QuartzCore"
    "-framework CoreGraphics"
    "-lc++"
)

set_target_properties(TestImGuiMetal PROPERTIES
    SUFFIX ".dylib"
    PREFIX ""
    LINK_FLAGS "-dynamiclib -undefined dynamic_lookup"
)
