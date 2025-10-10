# -*- cmake -*-

# cmake_minimum_required should appear before any
# other commands to guarantee full compatibility
# with the version specified
cmake_minimum_required(VERSION 3.16.0...4.1.0 FATAL_ERROR)

set(CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/cmake"  "${CMAKE_CURRENT_BINARY_DIR}")

# Set out base channel
set(VIEWER_CHANNEL "Alchemy Test" CACHE STRING "Viewer Channel Name")

# Build feature options
option(USE_DISCORD "Enable Discord SDK and Rich Prescence support" OFF)
option(USE_FMODSTUDIO "Enable support for the FMOD Studio audio engine" OFF)
option(USE_KDU "Enable support for the Kakadu JPEG2000 decoding library" OFF)
option(USE_NDOF "Use NDOF space navigator joystick library." ON)
option(USE_NVAPI "Use NVidia NVAPI library for gpu profile support" ON)
option(USE_OPENAL "Enable support for the OpenAL audio engine" ON)
option(USE_SDL_WINDOW "Build with SDL based window management and input" OFF)
option(USE_TRACY "Use Tracy profiler." OFF)
option(USE_TRACY_ON_DEMAND "Use on-demand Tracy profiling." ON)
option(USE_TRACY_LOCAL_ONLY "Disallow remote Tracy profiling." OFF)
option(USE_TRACY_GPU "Use Tracy GPU profiling" OFF)
option(USE_VCPKG "USE VCPKG" ON)

# Setup proprietary libraries
if (INSTALL_PROPRIETARY)
  set(USE_DISCORD ON CACHE BOOL "Enable Discord SDK" FORCE)
  set(USE_FMODSTUDIO ON CACHE BOOL "Using FMODSTUDIO sound library." FORCE)
  #set(USE_KDU ON CACHE BOOL "Use Kakadu library." FORCE)
endif (INSTALL_PROPRIETARY)

# Setup SDL feature flag
if (VCPKG_TARGET_IS_LINUX)
  set(USE_SDL_WINDOW ON CACHE BOOL "Build with SDL based window management and input" FORCE)
endif ()

if (USE_SDL_WINDOW)
  list(APPEND VCPKG_MANIFEST_FEATURES "sdl3")
endif()

# Setup Tracy feature flag

# Default Tracy profiling on for test builds, but off for all others
string(TOLOWER ${VIEWER_CHANNEL} channel_lower)
if(channel_lower MATCHES "^alchemy test")
  set(USE_SDL_WINDOW ON CACHE BOOL "Use Tracy profiler.")
  option(USE_TRACY "Use Tracy profiler." ON)
endif()

if (USE_TRACY)
  list(APPEND VCPKG_MANIFEST_FEATURES "tracy")
endif()

set(ROOT_PROJECT_NAME "Alchemy" CACHE STRING
    "The root project/makefile/solution name. Defaults to Alchemy.")
project(${ROOT_PROJECT_NAME})

set( USE_AUTOBUILD_3P ON )

if (NOT DEFINED CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 20)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_SCAN_FOR_MODULES OFF) # This slows down build massively

set(CMAKE_SKIP_TEST_ALL_DEPENDENCY OFF)
set(CMAKE_OPTIMIZE_DEPENDENCIES ON)

set(CMAKE_COLOR_DIAGNOSTICS ON)

# Speeds up cmake generation significantly in some cases
set(CMAKE_XCODE_GENERATE_TOP_LEVEL_PROJECT_ONLY ON)

include(Variables)
include(BuildVersion)
include(00-Common)

if (LL_TESTS)
  include(ProcessorCount)
  ProcessorCount(NUM_CORES)

  # Set parallel level to decrease test runtime
  set(CMAKE_CTEST_ARGUMENTS -j${NUM_CORES} --output-on-failure)

  # Set up our test targets
  set(CTEST_TEST_TARGET_ALIAS BUILD_AND_RUN_TESTS)
  include(CTest)

  set_target_properties(BUILD_AND_RUN_TESTS
        PROPERTIES
        FOLDER "CMakePredefinedTargets"
        )

  add_custom_target(BUILD_TESTS)
  add_dependencies(BUILD_AND_RUN_TESTS BUILD_TESTS)

  set_target_properties(BUILD_TESTS
        PROPERTIES
        FOLDER "CMakePredefinedTargets"
        )
endif ()

if (NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE RelWithDebInfo CACHE STRING
      "Build type.  One of: Debug Release RelWithDebInfo" FORCE)
endif (NOT CMAKE_BUILD_TYPE)

# Declare Dependecy Includes
include(ZLIBNG)
include(OpenSSL)
include(CURL)
include(FreeType)
include(PNG)
include(Boost)
include(LLPrimitive)
include(EXPAT)
include(APR)
include(OPENAL)

add_subdirectory(cmake)

if (USE_PRECOMPILED_HEADERS)
  add_subdirectory(llprecompiled)
endif ()
add_subdirectory(llaudio)
add_subdirectory(llappearance)
add_subdirectory(llcharacter)
add_subdirectory(llcommon)
add_subdirectory(llcorehttp)
add_subdirectory(llimage)
add_subdirectory(llkdu)
add_subdirectory(llimagej2coj)
add_subdirectory(llinventory)
add_subdirectory(llmath)
add_subdirectory(llmeshoptimizer)
add_subdirectory(llmessage)
add_subdirectory(llprimitive)
add_subdirectory(llrender)
add_subdirectory(llfilesystem)
add_subdirectory(llwebrtc)
add_subdirectory(llwindow)
add_subdirectory(llxml)

if (WINDOWS)
  add_subdirectory(copy_win_scripts)
endif (WINDOWS)

add_custom_target(BUILD_VIEWER)

set_target_properties(BUILD_VIEWER
      PROPERTIES
      FOLDER "CMakePredefinedTargets"
      )

if (NOT USE_BUGSPLAT)
  add_subdirectory(llcrashlogger)
endif (NOT USE_BUGSPLAT)

add_subdirectory(llplugin)
add_subdirectory(llui)
add_subdirectory(viewer_components)

if( LL_TESTS )
  # Legacy C++ tests. Build always, run if LL_TESTS is true.
  add_subdirectory(test)
endif()

if (ENABLE_MEDIA_PLUGINS)
  # viewer media plugins
  add_subdirectory(media_plugins)
endif (ENABLE_MEDIA_PLUGINS)

if (USE_BUGSPLAT)
    if (BUGSPLAT_DB)
        message(STATUS "Building with BugSplat; database '${BUGSPLAT_DB}'")
    else (BUGSPLAT_DB)
        message(WARNING "Building with BugSplat, but no database name set (BUGSPLAT_DB)")
    endif (BUGSPLAT_DB)
else (USE_BUGSPLAT)
    message(STATUS "Not building with BugSplat")
endif (USE_BUGSPLAT)

add_subdirectory(newview)
add_dependencies(BUILD_VIEWER alchemy-bin)

# sets the 'startup project' for debugging from visual studio.
set_property(DIRECTORY PROPERTY VS_STARTUP_PROJECT ${VIEWER_BINARY_NAME})

add_subdirectory(doxygen EXCLUDE_FROM_ALL)

if (LL_TESTS)
  # Define after the custom targets are created so
  # individual apps can add themselves as dependencies
  add_subdirectory(integration_tests)
endif (LL_TESTS)

