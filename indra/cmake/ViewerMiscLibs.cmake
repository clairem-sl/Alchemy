# -*- cmake -*-
include(Prebuilt)

if (LINUX)
  add_library( ll::fontconfig INTERFACE IMPORTED )

  find_package(Fontconfig REQUIRED)
  target_link_libraries( ll::fontconfig INTERFACE  Fontconfig::Fontconfig )
endif (LINUX)

use_prebuilt_binary(slvoice)

if (NOT USE_VCPKG)
  use_prebuilt_binary(viewer-fonts)
endif ()
use_prebuilt_binary(emoji_shortcodes)
