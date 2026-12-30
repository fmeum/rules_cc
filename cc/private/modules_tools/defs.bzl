# Copyright 2026 The Bazel Authors. All rights reserved.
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

"""Rules that build the C++20 modules tools without depending on them."""

load("//cc:find_cc_toolchain.bzl", "CC_TOOLCHAIN_TYPE", "find_cc_toolchain")
load("//cc/common:cc_common.bzl", "cc_common")

def _cpp_modules_tool_impl(ctx):
    cc_toolchain = find_cc_toolchain(ctx, mandatory = False)
    if not cc_toolchain:
        # Builds that don't use modules must not require a C++ toolchain for the
        # execution platform.
        return []
    feature_configuration = cc_common.configure_features(
        ctx = ctx,
        cc_toolchain = cc_toolchain,
        requested_features = ctx.features,
        unsupported_features = ctx.disabled_features,
    )
    _, compilation_outputs = cc_common.compile(
        actions = ctx.actions,
        name = ctx.label.name,
        cc_toolchain = cc_toolchain,
        feature_configuration = feature_configuration,
        srcs = ctx.files.srcs,
        private_hdrs = ctx.files.hdrs,
        # A select() on //cc/compiler would depend on current_cc_toolchain, which
        # can depend on the tools built with this rule.
        user_compile_flags = ["/std:c++17", "/EHsc"] if cc_toolchain.compiler in ["msvc-cl", "clang-cl"] else ["-std=c++17", "-fexceptions"],
    )
    linking_outputs = cc_common.link(
        actions = ctx.actions,
        name = ctx.label.name,
        cc_toolchain = cc_toolchain,
        feature_configuration = feature_configuration,
        compilation_outputs = compilation_outputs,
    )
    return [DefaultInfo(files = depset([linking_outputs.executable]))]

# cc_binary depends on the C++20 modules tools, so they can't be built with it.
cpp_modules_tool = rule(
    implementation = _cpp_modules_tool_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = [".cc"]),
        "hdrs": attr.label_list(allow_files = [".h", ".hpp"]),
    },
    fragments = ["cpp"],
    # use_cc_toolchain() also requests the tools built with this rule.
    toolchains = [config_common.toolchain_type(CC_TOOLCHAIN_TYPE, mandatory = False)],
)

def _single_file(files):
    return files[0] if files else None

def _cpp_modules_tools_impl(ctx):
    return [platform_common.ToolchainInfo(
        aggregate_ddi = _single_file(ctx.files.aggregate_ddi),
        generate_modmap = _single_file(ctx.files.generate_modmap),
    )]

cpp_modules_tools = rule(
    implementation = _cpp_modules_tools_impl,
    attrs = {
        "aggregate_ddi": attr.label(cfg = "exec", allow_files = True, mandatory = True),
        "generate_modmap": attr.label(cfg = "exec", allow_files = True, mandatory = True),
    },
)
