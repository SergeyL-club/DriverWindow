const builtin = @import("builtin");
const sdk = @import("sdk");
const window_sdk = @import("window_sdk");
const state = @import("state.zig");

const backend = switch (builtin.os.tag) {
    .windows => @import("backend/win32.zig"),
    else => @import("backend/stub.zig"),
};

const AllocatorApi = sdk.AllocatorApi;
const ResourcesApi = sdk.ResourcesApi;
const EntityID = sdk.EntityID;
const SliceViewConst = sdk.SliceViewConst;

const WindowApi = window_sdk.WindowApi;
const WindowDesc = window_sdk.WindowDesc;
const NativeSurface = window_sdk.NativeSurface;
const KeyEvent = window_sdk.KeyEvent;
const MouseButtonEvent = window_sdk.MouseButtonEvent;
const CharEvent = window_sdk.CharEvent;
const CursorPos = window_sdk.CursorPos;
const CursorShape = window_sdk.CursorShape;
const MouseDelta = window_sdk.MouseDelta;

const WindowState = state.WindowState;

/// Ресурс в `World.resources`, хранящий активный контекст `window`.
pub const WindowContextRes = extern struct {
    ptr: ?*WindowState,
};

const Info: sdk.PackageInfo = .{
    .name = .sliceOf("window"),
    .version = .{ .major = 0, .minor = 1, .patch = 0 },
};

const Requires = sdk.RequireSchema(&.{});

const Imports = sdk.ImportSchema(&.{
    .add("allocator", AllocatorApi),
    .add("resources", ResourcesApi),
});

const Exports = sdk.ExportSchema(&.{
    .named("window.api", WindowApi),
});

const Phases = sdk.PhaseSchema(&.{
    .add("Input", .{ .order = 1, .needs_barrier = true }),
});

const PumpQuery = sdk.QuerySchema(&.{});

const Systems = sdk.SystemSchema(&.{
    .add("window.pump", "Input", pumpStep, PumpQuery, .{
        .single_threaded = true,
        .affinity = .main_thread,
    }),
});

var active_state: ?*WindowState = null;

fn apiCreate(raw: ?*anyopaque, desc: *const WindowDesc) callconv(.c) EntityID {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.allocSlot() orelse return .empty;
    if (!backend.createWindow(st, slot, desc)) {
        slot.* = .{};
        return .empty;
    }
    return slot.entity;
}

fn apiDestroy(raw: ?*anyopaque, window: EntityID) callconv(.c) void {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return;
    backend.destroyWindow(st, slot);
}

fn apiShouldClose(raw: ?*anyopaque, window: EntityID) callconv(.c) bool {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return true;
    return slot.should_close;
}

fn apiSetTitle(raw: ?*anyopaque, window: EntityID, title: SliceViewConst(u8)) callconv(.c) bool {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return false;
    return backend.setTitle(st, slot, title.atSlice());
}

fn apiSetFullscreen(raw: ?*anyopaque, window: EntityID, fullscreen: bool) callconv(.c) bool {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return false;
    return backend.setFullscreen(slot, fullscreen);
}

fn apiIsFullscreen(raw: ?*anyopaque, window: EntityID) callconv(.c) bool {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return false;
    return slot.fullscreen;
}

fn apiIsFocused(raw: ?*anyopaque, window: EntityID) callconv(.c) bool {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return false;
    return slot.focused;
}

fn apiIsMinimized(raw: ?*anyopaque, window: EntityID) callconv(.c) bool {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return false;
    return slot.minimized;
}

fn apiGetSurface(raw: ?*anyopaque, window: EntityID, out: *NativeSurface) callconv(.c) bool {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return false;
    return backend.getSurface(st, slot, out);
}

fn apiPollKey(raw: ?*anyopaque, out: *KeyEvent) callconv(.c) bool {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    out.* = st.key_queue.pop() orelse return false;
    return true;
}

fn apiPollMouseButton(raw: ?*anyopaque, out: *MouseButtonEvent) callconv(.c) bool {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    out.* = st.mouse_queue.pop() orelse return false;
    return true;
}

fn apiPollChar(raw: ?*anyopaque, out: *CharEvent) callconv(.c) bool {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    out.* = st.char_queue.pop() orelse return false;
    return true;
}

fn apiGetCursorPos(raw: ?*anyopaque, window: EntityID) callconv(.c) CursorPos {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return .{ .x = 0.0, .y = 0.0, .inside = false };
    return slot.cursor_pos;
}

fn apiSetCursorShape(raw: ?*anyopaque, window: EntityID, shape: CursorShape) callconv(.c) void {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return;
    backend.setCursorShape(st, slot, shape);
}

fn apiSetMouseCapture(raw: ?*anyopaque, window: EntityID, captured: bool) callconv(.c) bool {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return false;
    return backend.setMouseCapture(st, slot, captured);
}

fn apiIsMouseCaptured(raw: ?*anyopaque, window: EntityID) callconv(.c) bool {
    const st: *const WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlotConst(window) orelse return false;
    return slot.mouse_captured;
}

fn apiTakeMouseDelta(raw: ?*anyopaque, window: EntityID) callconv(.c) MouseDelta {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return .{ .dx = 0.0, .dy = 0.0 };
    const delta = slot.mouse_delta;
    slot.mouse_delta = .{ .dx = 0.0, .dy = 0.0 };
    return delta;
}

fn apiTakeScrollDelta(raw: ?*anyopaque, window: EntityID) callconv(.c) MouseDelta {
    const st: *WindowState = @ptrCast(@alignCast(raw.?));
    const slot = st.findSlot(window) orelse return .{ .dx = 0.0, .dy = 0.0 };
    const delta = slot.scroll_delta;
    slot.scroll_delta = .{ .dx = 0.0, .dy = 0.0 };
    return delta;
}

fn pumpStep(_: PumpQuery.View) callconv(.c) void {
    backend.pumpEvents();
}

const WINDOW_VTABLE: WindowApi.VTable = .{
    .create = apiCreate,
    .destroy = apiDestroy,
    .shouldClose = apiShouldClose,
    .setTitle = apiSetTitle,
    .setFullscreen = apiSetFullscreen,
    .isFullscreen = apiIsFullscreen,
    .isFocused = apiIsFocused,
    .isMinimized = apiIsMinimized,
    .getSurface = apiGetSurface,
    .pollKey = apiPollKey,
    .pollMouseButton = apiPollMouseButton,
    .pollChar = apiPollChar,
    .getCursorPos = apiGetCursorPos,
    .setCursorShape = apiSetCursorShape,
    .setMouseCapture = apiSetMouseCapture,
    .isMouseCaptured = apiIsMouseCaptured,
    .takeMouseDelta = apiTakeMouseDelta,
    .takeScrollDelta = apiTakeScrollDelta,
};

export fn package(info: *sdk.PackageInfo, requires: *sdk.RequiresOut, imports: *sdk.ImportsOut, exports: *sdk.ExportsOut) callconv(.c) bool {
    return Info.applyTo(info) and
        Requires.applyTo(requires) and
        Imports.applyTo(imports) and
        Exports.applyTo(exports);
}

export fn schedule(phases: *sdk.PhasesOut, systems: *sdk.SystemsOut) callconv(.c) bool {
    return Phases.applyTo(phases) and Systems.applyTo(systems);
}

export fn init(imp: Imports.View, exp: Exports.View) callconv(.c) bool {
    const alloc_api = imp.get("allocator", AllocatorApi);
    const gpa = alloc_api.stdAllocator();
    const res = imp.get("resources", ResourcesApi);

    const st = gpa.create(WindowState) catch return false;
    errdefer gpa.destroy(st);

    st.* = WindowState.initEmpty(alloc_api);
    if (!backend.initPlatform(st)) return false;
    errdefer backend.deinitPlatform(st);

    if (!res.insertType(WindowContextRes, .{ .ptr = st })) return false;
    active_state = st;

    const slot = exp.entry(WindowApi);
    slot.setCtx(st);
    slot.setVTable(&WINDOW_VTABLE);
    return true;
}

export fn reload(imp: Imports.View, exp: Exports.View) callconv(.c) bool {
    const slot = exp.entry(WindowApi);
    slot.setVTable(&WINDOW_VTABLE);

    const st = slot.getCtx(WindowState) orelse return false;
    st.alloc_api = imp.get("allocator", AllocatorApi);
    _ = imp.get("resources", ResourcesApi).insertType(WindowContextRes, .{ .ptr = st });
    active_state = st;
    return true;
}

export fn deinit(imp: Imports.View, exp: Exports.View) callconv(.c) void {
    const gpa = imp.get("allocator", AllocatorApi).stdAllocator();
    const slot = exp.entry(WindowApi);
    if (slot.getCtx(WindowState)) |st| {
        _ = imp.get("resources", ResourcesApi).removeType(WindowContextRes);
        backend.deinitPlatform(st);
        gpa.destroy(st);
        slot.setCtx(null);
    }
    active_state = null;
}
