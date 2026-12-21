const std = @import("std");
const sdl = @import("sdl3");
const options = @import("consumer_options");

pub fn main(init: std.process.Init) !void {
    _ = init;

    const version = sdl.version();

    // Verify that the linked SDL version matches the headers.
    try std.testing.expectEqual(
        @as(u32, sdl.raw.SDL_MAJOR_VERSION),
        version.major,
    );

    try std.testing.expectEqual(
        @as(u32, sdl.raw.SDL_MINOR_VERSION),
        version.minor,
    );

    try std.testing.expectEqual(
        @as(u32, sdl.raw.SDL_MICRO_VERSION),
        version.micro,
    );

    // Verify dependency build option propagation.
    try std.testing.expectEqual(
        options.expected_vulkan,
        sdl.features.vulkan,
    );

    try std.testing.expectEqual(
        options.expected_vulkan,
        sdl.vulkan.enabled,
    );

    comptime {
        if (@hasDecl(sdl.vulkan, "createSurface") != options.expected_vulkan) {
            @compileError("Unexpected Vulkan API availability");
        }
    }

    // No display or audio hardware is required.
    try sdl.init(.{});
    defer sdl.quit();

    const surface = try sdl.Surface.init(8, 8, .rgba32);
    defer surface.deinit();

    const renderer = try sdl.Renderer.initSoftware(surface);
    defer renderer.deinit();

    const color = sdl.Color.rgba(32, 64, 128, 255);

    try renderer.setDrawColor(color);
    try renderer.clear();
    try renderer.present();

    try std.testing.expectEqual(
        color,
        try surface.readPixel(0, 0),
    );

    std.debug.print(
        "SDL {f} ({s})\nVulkan: {}\nConsumer integration: OK\n",
        .{
            version,
            sdl.platform(),
            sdl.features.vulkan,
        },
    );
}
