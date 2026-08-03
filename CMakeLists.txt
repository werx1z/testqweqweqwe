cmake_minimum_required(VERSION 3.15)
project(ImGuiNoMetal)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fobjc-arc -std=c++17 -O2")

set(IMGUI_DIR "${CMAKE_CURRENT_SOURCE_DIR}/ImGui")

set(SOURCES
    main.mm
    ${IMGUI_DIR}/imgui.cpp
    ${IMGUI_DIR}/imgui_draw.cpp
    ${IMGUI_DIR}/imgui_widgets.cpp
    ${IMGUI_DIR}/imgui_tables.cpp
)

add_library(ImGuiNoMetal SHARED ${SOURCES})

target_include_directories(ImGuiNoMetal PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${IMGUI_DIR}
    ${IMGUI_DIR}/misc/stb
)

target_link_libraries(ImGuiNoMetal
    "-framework Foundation"
    "-framework UIKit"
    "-framework CoreGraphics"
    "-lc++"
)

set_target_properties(ImGuiNoMetal PROPERTIES
    SUFFIX ".dylib"
    PREFIX ""
    LINK_FLAGS "-dynamiclib -undefined dynamic_lookup"
)
