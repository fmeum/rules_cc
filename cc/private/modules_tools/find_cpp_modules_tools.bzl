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

"""Lookup of the C++20 modules tools."""

load("//cc/private:toolchain_types.bzl", "CPP_MODULES_TOOLS_TOOLCHAIN_TYPE")

def find_cpp_modules_tools(ctx):
    """Returns the tools required to compile C++20 modules.

    Args:
      ctx: The rule or aspect context.

    Returns:
      A ToolchainInfo or None if modules are disabled or the rule doesn't request the tools.
    """
    toolchains = getattr(ctx, "toolchains", None)
    if toolchains == None or CPP_MODULES_TOOLS_TOOLCHAIN_TYPE not in toolchains:
        return None
    tools = toolchains[CPP_MODULES_TOOLS_TOOLCHAIN_TYPE]
    return tools if tools and tools.aggregate_ddi and tools.generate_modmap else None
