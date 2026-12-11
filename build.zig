const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const core_dep = b.dependency("driver_core", .{
        .target = target,
        .optimize = optimize,
    });
    const sdk_mod = core_dep.module("sdk");

    // Публичный C-ABI контракт окна для потребителей (`driver_window.module("sdk")`).
    const window_sdk_mod = b.addModule("sdk", .{
        .root_source_file = b.path("package/sdk/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    window_sdk_mod.addImport("sdk", sdk_mod);

    // Динамическая библиотека пакета (`window.dll`).
    const window_mod = b.createModule(.{
        .root_source_file = b.path("package/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    window_mod.addImport("sdk", sdk_mod);
    window_mod.addImport("window_sdk", window_sdk_mod);

    const window_lib = b.addLibrary(.{
        .name = "window",
        .linkage = .dynamic,
        .root_module = window_mod,
    });
    b.installArtifact(window_lib);

    const test_step = b.step("test", "Run window SDK tests");
    const sdk_tests = b.addTest(.{ .root_module = window_sdk_mod });
    test_step.dependOn(&b.addRunArtifact(sdk_tests).step);
}
