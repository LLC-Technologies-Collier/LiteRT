#
# Copyright 2021 The TensorFlow Authors. All Rights Reserved.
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
  find_package(cpuinfo CONFIG QUIET)
  if(cpuinfo_FOUND)
    if(TARGET cpuinfo::cpuinfo AND NOT TARGET cpuinfo)
      add_library(cpuinfo ALIAS cpuinfo::cpuinfo)
    endif()
    message(STATUS "Using system cpuinfo via find_package(CONFIG)")
    return()
  endif()
endif()

include(cpuinfo)
