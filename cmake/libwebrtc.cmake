# Provides the prebuilt libwebrtc of flutter_webrtc with a pinned SHA-256.
#
# flutter_webrtc downloads libwebrtc from GitHub without checking it, if its
# archive is missing. This file puts the archive into the download folder of
# the plugin first: from the mirror in MML_LIBWEBRTC_MIRROR, if set, otherwise
# from GitHub, and always checked against the hash below. The mirror is a base
# url (https:// or file://) containing <version>/<asset>.zip like the releases
# of webrtc-sdk. An archive with another hash stops the build.
#
# After an update of flutter_webrtc the build stops, until the version and the
# hashes below match its libwebrtc_version.ini.

set(MML_LIBWEBRTC_VERSION "m150.7871.10")
set(MML_LIBWEBRTC_SHA256_win-x64 "07bbc368878aa79b4e1dc30f94f6184f34ce6d9b7bec48452b0850221be98120")
set(MML_LIBWEBRTC_SHA256_win-arm64 "f1bd5513f09f1420d72aa49c730ac84a0b4cac2c3277c67fbc8825c4c07ef155")
set(MML_LIBWEBRTC_SHA256_linux-x64 "74472289b318d4302ac70ab6d1a55ae051b6914dac13935fd7a63954c3f407ab")
set(MML_LIBWEBRTC_SHA256_linux-arm64 "f5e55c772548796797212fa3bfdb456ef7858f676ae8d0771b39e805216e9bda")

set(_plugin "${CMAKE_CURRENT_SOURCE_DIR}/flutter/ephemeral/.plugin_symlinks/flutter_webrtc")
if(NOT EXISTS "${_plugin}/third_party/libwebrtc_version.ini")
  return()
endif()
get_filename_component(_third_party "${_plugin}/third_party" REALPATH)

file(STRINGS "${_third_party}/libwebrtc_version.ini" _version_line REGEX "^binary_version")
string(REGEX REPLACE "^binary_version[ \t]*=[ \t]*" "" _plugin_version "${_version_line}")
string(STRIP "${_plugin_version}" _plugin_version)
if(NOT _plugin_version STREQUAL MML_LIBWEBRTC_VERSION)
  message(FATAL_ERROR "libwebrtc: flutter_webrtc needs ${_plugin_version}, cmake/libwebrtc.cmake pins ${MML_LIBWEBRTC_VERSION}. Update the version and hashes.")
endif()

if(WIN32)
  set(_os "win")
  string(TOLOWER "${CMAKE_GENERATOR_PLATFORM}" _arch)
  if(NOT _arch STREQUAL "arm64")
    set(_arch "x64")
  endif()
else()
  set(_os "linux")
  if(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64")
    set(_arch "arm64")
  else()
    set(_arch "x64")
  endif()
endif()

set(_asset "libwebrtc-${_os}-${_arch}-release")
set(_hash "${MML_LIBWEBRTC_SHA256_${_os}-${_arch}}")
set(_zip "${_third_party}/downloads/${_asset}.zip")

if(EXISTS "${_zip}")
  file(SHA256 "${_zip}" _actual)
  if(NOT _actual STREQUAL _hash)
    message(WARNING "libwebrtc: ${_zip} has another hash, it is loaded again.")
    file(REMOVE "${_zip}")
    file(REMOVE_RECURSE "${_third_party}/libwebrtc")
  endif()
endif()

if(NOT EXISTS "${_zip}")
  if(DEFINED ENV{MML_LIBWEBRTC_MIRROR} AND NOT "$ENV{MML_LIBWEBRTC_MIRROR}" STREQUAL "")
    string(REGEX REPLACE "/+$" "" _base "$ENV{MML_LIBWEBRTC_MIRROR}")
  else()
    set(_base "https://github.com/webrtc-sdk/webrtc-build/releases/download")
  endif()
  set(_url "${_base}/${MML_LIBWEBRTC_VERSION}/${_asset}.zip")
  message(STATUS "libwebrtc: ${_url}")
  file(MAKE_DIRECTORY "${_third_party}/downloads")
  file(DOWNLOAD "${_url}" "${_zip}.part" EXPECTED_HASH SHA256=${_hash} STATUS _status)
  list(GET _status 0 _code)
  if(NOT _code EQUAL 0)
    file(REMOVE "${_zip}.part")
    message(FATAL_ERROR "libwebrtc: ${_url} could not be loaded or has another hash: ${_status}")
  endif()
  file(RENAME "${_zip}.part" "${_zip}")
  file(REMOVE_RECURSE "${_third_party}/libwebrtc")
endif()
