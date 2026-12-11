const window_sdk = @import("window_sdk");
const state = @import("../state.zig");

const WindowState = state.WindowState;
const WindowSlot = state.WindowSlot;

pub fn initPlatform(_: *WindowState) bool {
    return false;
}

pub fn deinitPlatform(_: *WindowState) void {}

pub fn pumpEvents() void {}

pub fn createWindow(_: *WindowState, _: *WindowSlot, _: *const window_sdk.WindowDesc) bool {
    return false;
}

pub fn destroyWindow(_: *WindowState, slot: *WindowSlot) void {
    slot.* = .{};
}

pub fn setTitle(_: *WindowState, _: *WindowSlot, _: []const u8) bool {
    return false;
}

pub fn setFullscreen(_: *WindowSlot, _: bool) bool {
    return false;
}

pub fn getSurface(_: *const WindowState, _: *const WindowSlot, out: *window_sdk.NativeSurface) bool {
    out.* = .empty;
    return false;
}

pub fn setCursorShape(_: *WindowState, slot: *WindowSlot, shape: window_sdk.CursorShape) void {
    slot.cursor_shape = shape;
}

pub fn setMouseCapture(_: *WindowState, _: *WindowSlot, _: bool) bool {
    return false;
}
