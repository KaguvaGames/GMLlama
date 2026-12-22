set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")
set(EXT_PUBLIC_HEADERS_TVOS "" CACHE STRING "not built")

# =============================================================================
# Sources
#  - src/core: commands and events, the game's side, texts. No platform code, no llama.cpp
#  - src/engine: the working side, on llama.cpp. It and extgen's header never meet: both have names that start with llama_
#  - src/native: the GML functions, a thread per model, files
#  - src/web: only for tools/web/build_wasm.sh
# =============================================================================
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp" "${SRC_DIR}/core/*.cpp" "${SRC_DIR}/engine/*.cpp")

if(ANDROID)
  # Devices with 16 KB memory pages (required by Google Play): NDK r28 aligns by default, r27 needs this
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
  target_link_libraries(${PROJECT_NAME} PRIVATE android)
elseif(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm")
  list(APPEND TARGET_SRCS ${_IOS_SRCS})
endif()

if(MSVC)
  file(TO_NATIVE_PATH "${CMAKE_SOURCE_DIR}" _native_dir)
  target_compile_options(${PROJECT_NAME} PRIVATE /utf-8 /bigobj "/d1trimfile:${_native_dir}")
  target_link_options(${PROJECT_NAME} PRIVATE "/PDBALTPATH:%_PDB%")
else()
  target_compile_options(${PROJECT_NAME} PRIVATE "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=GMLlama")
endif()

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")
