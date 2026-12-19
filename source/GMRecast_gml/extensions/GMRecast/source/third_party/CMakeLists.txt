cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: recastnavigation (Recast, Detour, DetourCrowd, DetourTileCache, DebugUtils) and fastlz, vendored.
#
#  - recastnavigation/ holds the sources of https://github.com/recastnavigation/recastnavigation at commit
#    9f4ce64458dfae86e1239c525ddc219c4e9e06f1 (2026-02-27, 1.6.0 + 367 commits; zlib licence, License.txt).
#    To update: copy <module>/Include and <module>/Source of a new commit over it and change COMMIT + the version
#    string in src/native/GMRecast_internal.h.
#  - fastlz/ is RecastDemo's copy of FastLZ (MIT), the tile cache compressor.
#  - Built as an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): the shared library on
#    desktop / Android and the static library in the iOS xcframework. (A separate static library would be left out of
#    the iOS .a: static libraries do not absorb the static libraries they link.)
#  - DT_POLYREF64 is off (32-bit poly refs: they fit a GML real exactly).
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

# __FILE__ must not put the folders of the computer that builds into the library
if(NOT MSVC)
  add_compile_options("-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
  target_compile_options(ext_third_party INTERFACE "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
endif()

set(RN_ROOT "${CMAKE_CURRENT_LIST_DIR}/recastnavigation")
set(FASTLZ_ROOT "${CMAKE_CURRENT_LIST_DIR}/fastlz")
if(NOT EXISTS "${RN_ROOT}/Recast/Include/Recast.h" OR NOT EXISTS "${FASTLZ_ROOT}/fastlz.c")
  message(FATAL_ERROR "[third_party] recastnavigation / fastlz sources not found. Searched: ${RN_ROOT}/Recast/Include/Recast.h, "
                      "${FASTLZ_ROOT}/fastlz.c")
endif()

set(RN_MODULES Recast Detour DetourCrowd DetourTileCache DebugUtils)
set(RN_SOURCES "")
set(RN_INCLUDES "")
foreach(m ${RN_MODULES})
  file(GLOB _src CONFIGURE_DEPENDS "${RN_ROOT}/${m}/Source/*.cpp")
  list(APPEND RN_SOURCES ${_src})
  list(APPEND RN_INCLUDES "${RN_ROOT}/${m}/Include")
endforeach()
list(FILTER RN_SOURCES EXCLUDE REGEX "RecastDump\\.cpp$")

add_library(tp_recast OBJECT ${RN_SOURCES} "${FASTLZ_ROOT}/fastlz.c")
set_target_properties(tp_recast PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden
                                           CXX_VISIBILITY_PRESET hidden CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON)
target_include_directories(tp_recast PUBLIC ${RN_INCLUDES} "${FASTLZ_ROOT}")
if(MSVC)
  target_compile_definitions(tp_recast PRIVATE _CRT_SECURE_NO_WARNINGS)
  # third-party code: keep its warnings out of our /W4 build
  target_compile_options(tp_recast PRIVATE /W1)
else()
  target_compile_options(tp_recast PRIVATE -w)
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_recast>)
# -isystem: our /W4 -Werror build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE ${RN_INCLUDES} "${FASTLZ_ROOT}")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread)
endif()
