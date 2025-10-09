# -*- cmake -*-
include_guard()
add_library(ll::mikktspace INTERFACE IMPORTED)

include(Prebuilt)
include(Linking)

use_system_binary(mikktspace)
use_prebuilt_binary(mikktspace)

target_include_directories(ll::mikktspace SYSTEM INTERFACE ${LIBS_PREBUILT_DIR}/include/)
