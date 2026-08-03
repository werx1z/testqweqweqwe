cmake_minimum_required(VERSION 3.15)
project(TestImGui)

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

add_library(TestImGui SHARED ${SOURCES})

target_include_directories(TestImGui PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${IMGUI_DIR}          # Путь к imgui.h
    ${IMGUI_DIR}          # 🔥 ДВАЖДЫ для внутренних файлов
)

target_link_libraries(TestImGui
    "-framework Foundation"
    "-framework UIKit"
    "-lc++"
)

set_target_properties(TestImGui PROPERTIES
    SUFFIX ".dylib"
    PREFIX ""
    LINK_FLAGS "-dynamiclib -undefined dynamic_lookup"
)
