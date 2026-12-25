# BSD 3-Clause License
#
# Copyright (c) 2023, Dror Smolarsky
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
# 1. Redistributions of source code must retain the above copyright notice,
#    this list of conditions and the following disclaimer.
#
# 2. Redistributions in binary form must reproduce the above copyright notice,
#    this list of conditions and the following disclaimer in the documentation
#    and/or other materials provided with the distribution.
#
# 3. Neither the name of the copyright holder nor the names of its
#    contributors may be used to endorse or promote products derived from
#    this software without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
# ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
# LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
# CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
# SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
# INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
# CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
# ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.

"""Xykivo percipio Metal draw triangels generated from points using object and
mesh shaders.

"""
load("@rules_cc//cc:defs.bzl", "objc_library")


load("@rules_apple//apple:macos.bzl", "macos_application")
load("@rules_apple//apple:versioning.bzl", "apple_bundle_version")
load("@rules_metal//:metal.bzl", "metal_binary")

metal_binary(
    name = "drawgentrishaders",
    srcs = glob([
        "shader/**/*.metal"
    ]) + ["src/common_types.h"],
    visibility = ["//visibility:private"],
)

# Note: the ObjC & Metal header common_types.h file must be placed in the src
# directory, since objc_library rules relative include paths specified with
#  -I or -quote, use the generated XCode project directory as the root path,
# and not the source directory.
# See https://bazel.build/reference/be/objective-c#objc_library copts parameter
# descripttion.
# This prevents placing this file in an include path
objc_library(
    name = "drawgentri",
    srcs = glob([
        "src/**/*.h",
        "src/**/*.m",
    ]),
    enable_modules = True,
    # The default module name is the full path to the target delimited by '_':
    # objc_metal_tour_drawgentri
    module_name = "drawgentri",
    target_compatible_with = select({
            "@platforms//os:osx": [],
            "//conditions:default": ["@platforms//:incompatible"],
    }),
    linkopts = ["-framework Metal", "-framework MetalKit"],
    data = [":drawgentrishaders"],
    visibility = ["//visibility:private"],
)

apple_bundle_version(
    name = "drawgentriversion",
    build_version = "0.0",
    visibility = ["//visibility:private"],
)

macos_application(
    name = "drawgentriapp",
    bundle_id = "com.xykivo.percipio.hello-cocoa",
    infoplists = [":Info.plist"],
    minimum_os_version = "11",
    version = ":drawgentriversion",
    deps = [":drawgentri"],
    target_compatible_with = select({
            "@platforms//os:osx": [],
            "//conditions:default": ["@platforms//:incompatible"],
    }),
    visibility = ["//visibility:private"],
)
