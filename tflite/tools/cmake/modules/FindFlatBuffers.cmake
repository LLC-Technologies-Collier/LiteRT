#
# Copyright 2020 The TensorFlow Authors. All Rights Reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

if(TFLITE_USE_SYSTEM_PACKAGES)
  # LiteRT uses flatbuffers::Vector::empty() (introduced in 24.3.25).
  # If a system FlatBuffers >= 24.3.25 is available:
  #  - Exact 25.9.23 matches the checked-in *_generated.h headers directly.
  #  - Any other version >= 24.3.25 uses system flatc to regenerate schemas
  #    out-of-tree into ${CMAKE_BINARY_DIR}/generated_flatbuffers.
  find_package(flatbuffers 24.3.25 CONFIG QUIET)
  if(NOT flatbuffers_FOUND)
    find_package(Flatbuffers 24.3.25 CONFIG QUIET)
  endif()
  if(NOT flatbuffers_FOUND AND NOT Flatbuffers_FOUND)
    find_package(FlatBuffers 24.3.25 CONFIG QUIET)
  endif()
  if(flatbuffers_FOUND OR Flatbuffers_FOUND OR FlatBuffers_FOUND)
    set(_tflite_fb_ver "${flatbuffers_VERSION}")
    if(NOT _tflite_fb_ver)
      set(_tflite_fb_ver "${Flatbuffers_VERSION}")
    endif()
    if(NOT _tflite_fb_ver)
      set(_tflite_fb_ver "${FlatBuffers_VERSION}")
    endif()
    set(_tflite_fb_ok TRUE)
    find_program(TFLITE_FLATC_EXECUTABLE flatc)
    if(NOT _tflite_fb_ver VERSION_EQUAL "25.9.23")
      if(TFLITE_FLATC_EXECUTABLE)
        set(TFLITE_REGENERATE_FLATBUFFERS_SCHEMAS TRUE CACHE BOOL
          "Regenerate FlatBuffers *_generated.h headers with system flatc" FORCE)
      else()
        set(_tflite_fb_ok FALSE)
        message(STATUS "System FlatBuffers ${_tflite_fb_ver} found without flatc; falling back to FetchContent")
      endif()
    endif()
    if(_tflite_fb_ok)
      set(FLATBUFFERS_FOUND TRUE)
      if(TARGET flatbuffers::flatbuffers_shared AND NOT TARGET flatbuffers::flatbuffers)
        add_library(flatbuffers::flatbuffers ALIAS flatbuffers::flatbuffers_shared)
      endif()
      set(FLATBUFFERS_LIBRARIES flatbuffers::flatbuffers)
      message(STATUS "Using system FlatBuffers ${_tflite_fb_ver} via find_package(CONFIG)")
      return()
    endif()
  else()
    message(STATUS "System FlatBuffers >= 24.3.25 not found; falling back to FetchContent")
  endif()
endif()

# tensorflow-lite uses find_package for this package, so override the system
# installation and build from source instead.
include(flatbuffers)
if(flatbuffers_POPULATED)
  set(FLATBUFFERS_FOUND TRUE)
  get_target_property(FLATBUFFERS_INCLUDE_DIRS flatbuffers INCLUDE_DIRECTORIES)
  add_library(flatbuffers::flatbuffers ALIAS flatbuffers)
  set(FLATBUFFERS_LIBRARIES flatbuffers)
  set(FLATBUFFERS_PROJECT_DIR "${flatbuffers_SOURCE_DIR}" CACHE STRING
    "Flatbuffers project dir"
  )
endif()

