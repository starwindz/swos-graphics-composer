# SWOS Graphics Composer -- C++ / Slint port of the Delphi program in
# ../sprite-analysis. Windows x64, MSVC.
#
#   src\build.cmd            (or)
#   cmake -S src -B build/obj -A x64 && cmake --build build/obj --config Release
#
# build\obj holds everything the build generates; the program, its DLLs and its
# data go to build\.
cmake_minimum_required(VERSION 3.21)
project(graphicsComposer VERSION 1.0.0 LANGUAGES CXX)

if(NOT WIN32 OR NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "This project builds a Win64 executable (use -A x64).")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

get_filename_component(GC_REPO "${CMAKE_CURRENT_SOURCE_DIR}/.." ABSOLUTE)
set(GC_THIRD_PARTY "${GC_REPO}/third_party")

# Where the finished program and its runtime data go.
set(GC_DIST "${GC_REPO}/build" CACHE PATH "Folder of the program and its data")

# Developer tools stay among the build files.
foreach(_cfg IN ITEMS "" _RELEASE _DEBUG _RELWITHDEBINFO _MINSIZEREL)
    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY${_cfg} "${CMAKE_BINARY_DIR}/bin")
endforeach()

set(Slint_DIR "${GC_THIRD_PARTY}/slint/lib/cmake/Slint" CACHE PATH "Slint C++ SDK")
set(SDL3_DIR "${GC_THIRD_PARTY}/SDL3/cmake" CACHE PATH "SDL3 development package")
find_package(Slint CONFIG)
find_package(SDL3 CONFIG)
if(NOT Slint_FOUND OR NOT SDL3_FOUND)
    message(FATAL_ERROR "Dependencies missing. Run:\n"
        "  powershell -ExecutionPolicy Bypass -File src\\scripts\\fetch_deps.ps1")
endif()
find_package(OpenGL REQUIRED)

# The prebuilt Slint package lists its features but does not define them, and
# its headers gate SoftwareRenderer on SLINT_FEATURE_RENDERER_SOFTWARE.
get_target_property(_slint_features Slint::Slint SLINT_ENABLED_FEATURES)
foreach(_feature IN LISTS _slint_features)
    target_compile_definitions(Slint::Slint INTERFACE SLINT_FEATURE_${_feature})
endforeach()

add_compile_options(/utf-8 /W3 /permissive- /MP)
add_compile_definitions(UNICODE _UNICODE NOMINMAX WIN32_LEAN_AND_MEAN _CRT_SECURE_NO_WARNINGS)

file(GLOB GC_CORE_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/core/*.cpp")
add_library(gc-core STATIC ${GC_CORE_SOURCES})
target_include_directories(gc-core PUBLIC core)
target_link_libraries(gc-core PUBLIC gdi32 user32 shell32 shlwapi advapi32 msimg32 comdlg32 ole32)

file(GLOB GC_APP_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/app/*.cpp")
file(GLOB GC_PLATFORM_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/platform/*.cpp")
add_executable(graphicsComposer WIN32 ${GC_APP_SOURCES} ${GC_PLATFORM_SOURCES}
    app/graphicsComposer.rc)
target_include_directories(graphicsComposer PRIVATE app platform)
target_link_libraries(graphicsComposer PRIVATE gc-core Slint::Slint SDL3::SDL3
    OpenGL::GL)
foreach(_cfg IN ITEMS "" _RELEASE _DEBUG _RELWITHDEBINFO _MINSIZEREL)
    set_property(TARGET graphicsComposer PROPERTY RUNTIME_OUTPUT_DIRECTORY${_cfg} "${GC_DIST}")
endforeach()
set_property(TARGET graphicsComposer PROPERTY SLINT_EMBED_RESOURCES embed-files)
slint_target_sources(graphicsComposer app/ui/main.slint)

add_custom_command(TARGET graphicsComposer POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        $<TARGET_FILE:slint_cpp-shared> $<TARGET_FILE:SDL3::SDL3>
        $<TARGET_FILE_DIR:graphicsComposer>
    VERBATIM)

# Runtime data (engine, project, output, ...) is copied next to the executable.
# Existing files are never overwritten, so work saved in build\ survives.
add_custom_target(runtime-data ALL
    COMMAND ${CMAKE_COMMAND} -DGC_SOURCE=${GC_REPO}/sprite-analysis
        -DGC_DEST=${GC_DIST} -P ${CMAKE_CURRENT_SOURCE_DIR}/cmake/copy_runtime.cmake
    COMMENT "Copying runtime data (new files only)"
    VERBATIM)

# Command-line driver for checking the encoders without the user interface.
file(GLOB GC_TOOL_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/tools/*.cpp")
if(GC_TOOL_SOURCES)
    add_executable(gc-verify ${GC_TOOL_SOURCES})
    target_link_libraries(gc-verify PRIVATE gc-core)
endif()
