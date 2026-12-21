const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const vulkan = b.option(
        bool,
        "vulkan",
        "Enable SDL Vulkan surface helpers",
    ) orelse false;

    const shared = b.option(
        bool,
        "shared",
        "Link SDL as a shared library",
    ) orelse false;

    const dependency = b.dependency("sdl3", .{
        .target = target,
        .optimize = optimize,
        .vulkan = vulkan,
        .shared = shared,
    });

    const options = b.addOptions();
    options.addOption(bool, "expected_vulkan", vulkan);

    const exe = b.addExecutable(.{
        .name = "sdl3-consumer",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{
                    .name = "sdl3",
                    .module = dependency.module("sdl3"),
                },
                .{
                    .name = "consumer_options",
                    .module = options.createModule(),
                },
            },
        }),
    });

    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    const run_step = b.step(
        "run",
        "Run the SDL3 consumer integration test",
    );

    run_step.dependOn(&run.step);
}
