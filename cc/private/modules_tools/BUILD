# Copyright 2024 The Bazel Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

load("@bazel_skylib//:bzl_library.bzl", "bzl_library")
load("//cc:cc_library.bzl", "cc_library")
load(":defs.bzl", "cpp_modules_tool", "cpp_modules_tools")

package(default_visibility = ["//cc:__subpackages__"])

licenses(["notice"])

_COPTS = select({
    "//cc/compiler:msvc-cl": [
        "/std:c++17",
        "/EHsc",
    ],
    "//cc/compiler:clang-cl": [
        "/std:c++17",
        "/EHsc",
    ],
    "//conditions:default": [
        "-std=c++17",
        "-fexceptions",
    ],
})

_FEATURES = [
    "-cpp_modules",
    "-no_exceptions",
]

cc_library(
    name = "common",
    srcs = ["common/common.cc"],
    hdrs = [
        "common/common.h",
        "common/json.hpp",
    ],
    copts = _COPTS,
    features = _FEATURES,
    visibility = [
        "//cc/private/modules_tools:__pkg__",
        "//tests/modules_tools:__pkg__",
    ],
)

cc_library(
    name = "aggregate-ddi-lib",
    srcs = ["aggregate-ddi/aggregate-ddi.cc"],
    hdrs = ["aggregate-ddi/aggregate-ddi.h"],
    copts = _COPTS,
    features = _FEATURES,
    visibility = [
        "//cc/private/modules_tools:__pkg__",
        "//tests/modules_tools:__pkg__",
    ],
    deps = [":common"],
)

cpp_modules_tool(
    name = "aggregate-ddi",
    srcs = [
        "aggregate-ddi/aggregate-ddi.cc",
        "aggregate-ddi/main.cc",
        "common/common.cc",
    ],
    hdrs = [
        "aggregate-ddi/aggregate-ddi.h",
        "common/common.h",
        "common/json.hpp",
    ],
    features = _FEATURES,
)

cc_library(
    name = "generate-modmap-lib",
    srcs = ["generate-modmap/generate-modmap.cc"],
    hdrs = ["generate-modmap/generate-modmap.h"],
    copts = _COPTS,
    features = _FEATURES,
    visibility = [
        "//cc/private/modules_tools:__pkg__",
        "//tests/modules_tools:__pkg__",
    ],
    deps = [":common"],
)

cpp_modules_tool(
    name = "generate-modmap",
    srcs = [
        "common/common.cc",
        "generate-modmap/generate-modmap.cc",
        "generate-modmap/main.cc",
    ],
    hdrs = [
        "common/common.h",
        "common/json.hpp",
        "generate-modmap/generate-modmap.h",
    ],
    features = _FEATURES,
)

config_setting(
    name = "cpp_modules_enabled",
    values = {"experimental_cpp_modules": "true"},
)

cpp_modules_tools(
    name = "modules_tools",
    aggregate_ddi = ":aggregate-ddi",
    generate_modmap = ":generate-modmap",
)

toolchain_type(
    name = "toolchain_type",
    visibility = ["//visibility:public"],
)

toolchain(
    name = "toolchain",
    target_settings = [":cpp_modules_enabled"],
    toolchain = ":modules_tools",
    toolchain_type = ":toolchain_type",
)

bzl_library(
    name = "defs",
    srcs = ["defs.bzl"],
    deps = [
        "//cc:find_cc_toolchain",
        "//cc/common:cc_common",
    ],
)

bzl_library(
    name = "find_cpp_modules_tools",
    srcs = ["find_cpp_modules_tools.bzl"],
    deps = ["//cc/private:toolchain_types"],
)

filegroup(
    name = "bzl_srcs",
    srcs = glob(["*.bzl"]),
    visibility = ["//cc/private:__pkg__"],
)

filegroup(
    name = "srcs",
    srcs = glob(["**"]),
    visibility = ["//cc/private:__pkg__"],
)
