const std = @import("std");
const sdk = @import("sdk");
const window_sdk = @import("window_sdk");
const state = @import("../state.zig");

const WindowState = state.WindowState;
const WindowSlot = state.WindowSlot;

const HWND = *opaque {};
const HINSTANCE = *opaque {};
const HICON = *opaque {};
const HCURSOR = *opaque {};
const HBRUSH = *opaque {};
const HMENU = *opaque {};
const HMONITOR = *opaque {};
const HDC = *opaque {};
const HRAWINPUT = *opaque {};
const ATOM = u16;
const UINT = u32;
const DWORD = u32;
const LONG = i32;
const BOOL = i32;
const WPARAM = usize;
const LPARAM = isize;
const LRESULT = isize;

const WS_OVERLAPPEDWINDOW: DWORD = 0x00CF0000;
const WS_POPUP: DWORD = 0x80000000;
const WS_VISIBLE: DWORD = 0x10000000;
const WS_THICKFRAME: DWORD = 0x00040000;
const WS_MAXIMIZEBOX: DWORD = 0x00010000;
const CW_USEDEFAULT: i32 = @bitCast(@as(u32, 0x80000000));
const SW_SHOW: i32 = 5;
const SW_HIDE: i32 = 0;

const WM_DESTROY: UINT = 0x0002;
const WM_SIZE: UINT = 0x0005;
const WM_SETFOCUS: UINT = 0x0007;
const WM_KILLFOCUS: UINT = 0x0008;
const WM_CLOSE: UINT = 0x0010;
const WM_SETCURSOR: UINT = 0x0020;
const WM_INPUT: UINT = 0x00FF;
const WM_KEYDOWN: UINT = 0x0100;
const WM_KEYUP: UINT = 0x0101;
const WM_CHAR: UINT = 0x0102;
const WM_SYSKEYDOWN: UINT = 0x0104;
const WM_SYSKEYUP: UINT = 0x0105;
const WM_MOUSEMOVE: UINT = 0x0200;
const WM_LBUTTONDOWN: UINT = 0x0201;
const WM_LBUTTONUP: UINT = 0x0202;
const WM_RBUTTONDOWN: UINT = 0x0204;
const WM_RBUTTONUP: UINT = 0x0205;
const WM_MBUTTONDOWN: UINT = 0x0207;
const WM_MBUTTONUP: UINT = 0x0208;
const WM_MOUSEWHEEL: UINT = 0x020A;
const WM_XBUTTONDOWN: UINT = 0x020B;
const WM_XBUTTONUP: UINT = 0x020C;
const WM_MOUSEHWHEEL: UINT = 0x020E;

const SIZE_MINIMIZED: WPARAM = 1;
const HTCLIENT: LRESULT = 1;
const GWL_STYLE: i32 = -16;
const GWL_EXSTYLE: i32 = -20;
const GWLP_USERDATA: i32 = -21;
const SWP_NOZORDER: UINT = 0x0004;
const SWP_NOOWNERZORDER: UINT = 0x0200;
const SWP_FRAMECHANGED: UINT = 0x0020;
const MONITOR_DEFAULTTONEAREST: DWORD = 2;
const RID_INPUT: UINT = 0x10000003;
const RIM_TYPEMOUSE: DWORD = 0;
const MOUSE_MOVE_ABSOLUTE: u16 = 0x0001;
const RIDEV_REMOVE: DWORD = 0x00000001;
const PM_REMOVE: UINT = 0x0001;
const WNDPROC = *const fn (hwnd: HWND, msg: UINT, wparam: WPARAM, lparam: LPARAM) callconv(.winapi) LRESULT;

const POINT = extern struct {
    x: LONG,
    y: LONG,
};

const RECT = extern struct {
    left: LONG,
    top: LONG,
    right: LONG,
    bottom: LONG,
};

const MSG = extern struct {
    hwnd: ?HWND,
    message: UINT,
    wparam: WPARAM,
    lparam: LPARAM,
    time: DWORD,
    pt: POINT,
    lprivate: DWORD,
};

const WNDCLASSEXW = extern struct {
    cbSize: UINT = @sizeOf(WNDCLASSEXW),
    style: UINT = 0x0003,
    lpfnWndProc: WNDPROC,
    cbClsExtra: i32 = 0,
    cbWndExtra: i32 = 0,
    hInstance: ?HINSTANCE,
    hIcon: ?HICON = null,
    hCursor: ?HCURSOR = null,
    hbrBackground: ?HBRUSH = null,
    lpszMenuName: ?[*:0]const u16 = null,
    lpszClassName: [*:0]const u16,
    hIconSm: ?HICON = null,
};

const MONITORINFO = extern struct {
    cbSize: DWORD = @sizeOf(MONITORINFO),
    rcMonitor: RECT = .{ .left = 0, .top = 0, .right = 0, .bottom = 0 },
    rcWork: RECT = .{ .left = 0, .top = 0, .right = 0, .bottom = 0 },
    dwFlags: DWORD = 0,
};

const RAWINPUTDEVICE = extern struct {
    usUsagePage: u16,
    usUsage: u16,
    dwFlags: DWORD,
    hwndTarget: ?HWND,
};

const RAWINPUTHEADER = extern struct {
    dwType: DWORD,
    dwSize: DWORD,
    hDevice: ?*anyopaque,
    wParam: WPARAM,
};

const RAWMOUSE = extern struct {
    usFlags: u16,
    ulButtons: DWORD,
    ulRawButtons: DWORD,
    lLastX: LONG,
    lLastY: LONG,
    ulExtraInformation: DWORD,
};

const RAWINPUT = extern struct {
    header: RAWINPUTHEADER,
    mouse: RAWMOUSE,
};

extern "kernel32" fn GetModuleHandleW(lpModuleName: ?[*:0]const u16) callconv(.winapi) ?HINSTANCE;
extern "user32" fn RegisterClassExW(lpWndClass: *const WNDCLASSEXW) callconv(.winapi) ATOM;
extern "user32" fn UnregisterClassW(lpClassName: [*:0]const u16, hInstance: ?HINSTANCE) callconv(.winapi) BOOL;
extern "user32" fn CreateWindowExW(dwExStyle: DWORD, lpClassName: [*:0]const u16, lpWindowName: [*:0]const u16, dwStyle: DWORD, X: i32, Y: i32, nWidth: i32, nHeight: i32, hWndParent: ?HWND, hMenu: ?HMENU, hInstance: ?HINSTANCE, lpParam: ?*anyopaque) callconv(.winapi) ?HWND;
extern "user32" fn DestroyWindow(hWnd: HWND) callconv(.winapi) BOOL;
extern "user32" fn DefWindowProcW(hWnd: HWND, Msg: UINT, wParam: WPARAM, lParam: LPARAM) callconv(.winapi) LRESULT;
extern "user32" fn PeekMessageW(lpMsg: *MSG, hWnd: ?HWND, wMsgFilterMin: UINT, wMsgFilterMax: UINT, wRemoveMsg: UINT) callconv(.winapi) BOOL;
extern "user32" fn TranslateMessage(lpMsg: *const MSG) callconv(.winapi) BOOL;
extern "user32" fn DispatchMessageW(lpMsg: *const MSG) callconv(.winapi) LRESULT;
extern "user32" fn ShowWindow(hWnd: HWND, nCmdShow: i32) callconv(.winapi) BOOL;
extern "user32" fn SetWindowTextW(hWnd: HWND, lpString: [*:0]const u16) callconv(.winapi) BOOL;
extern "user32" fn GetClientRect(hWnd: HWND, lpRect: *RECT) callconv(.winapi) BOOL;
extern "user32" fn GetWindowRect(hWnd: HWND, lpRect: *RECT) callconv(.winapi) BOOL;
extern "user32" fn AdjustWindowRectEx(lpRect: *RECT, dwStyle: DWORD, bMenu: BOOL, dwExStyle: DWORD) callconv(.winapi) BOOL;
extern "user32" fn SetWindowLongPtrW(hWnd: HWND, nIndex: i32, dwNewLong: isize) callconv(.winapi) isize;
extern "user32" fn GetWindowLongPtrW(hWnd: HWND, nIndex: i32) callconv(.winapi) isize;
extern "user32" fn SetWindowPos(hWnd: HWND, hWndInsertAfter: ?HWND, X: i32, Y: i32, cx: i32, cy: i32, uFlags: UINT) callconv(.winapi) BOOL;
extern "user32" fn MonitorFromWindow(hwnd: HWND, dwFlags: DWORD) callconv(.winapi) ?HMONITOR;
extern "user32" fn GetMonitorInfoW(hMonitor: HMONITOR, lpmi: *MONITORINFO) callconv(.winapi) BOOL;
extern "user32" fn GetDpiForWindow(hwnd: HWND) callconv(.winapi) UINT;
extern "user32" fn GetKeyState(nVirtKey: i32) callconv(.winapi) i16;
extern "user32" fn MapVirtualKeyW(uCode: UINT, uMapType: UINT) callconv(.winapi) UINT;
extern "user32" fn LoadCursorW(hInstance: ?HINSTANCE, lpCursorName: usize) callconv(.winapi) ?HCURSOR;
extern "user32" fn SetCursor(hCursor: ?HCURSOR) callconv(.winapi) ?HCURSOR;
extern "user32" fn ShowCursor(bShow: BOOL) callconv(.winapi) i32;
extern "user32" fn SetCapture(hWnd: HWND) callconv(.winapi) ?HWND;
extern "user32" fn ReleaseCapture() callconv(.winapi) BOOL;
extern "user32" fn ClipCursor(lpRect: ?*const RECT) callconv(.winapi) BOOL;
extern "user32" fn ClientToScreen(hWnd: HWND, lpPoint: *POINT) callconv(.winapi) BOOL;
extern "user32" fn RegisterRawInputDevices(pRawInputDevices: [*]const RAWINPUTDEVICE, uiNumDevices: UINT, cbSize: UINT) callconv(.winapi) BOOL;
extern "user32" fn GetRawInputData(hRawInput: HRAWINPUT, uiCommand: UINT, pData: ?*anyopaque, pcbSize: *UINT, cbSizeHeader: UINT) callconv(.winapi) UINT;

const WindowContext = struct {
    state: *WindowState,
    slot: *WindowSlot,
};

pub const Win32Platform = struct {
    hinstance: ?HINSTANCE,
    class_atom: ATOM,
    cursor_visible: bool,
};

const CLASS_NAME = std.unicode.utf8ToUtf16LeStringLiteral("DriverCoreWindowClass");

fn readModifiers() window_sdk.KeyMods {
    return .{
        .shift = (GetKeyState(0x10) < 0),
        .ctrl = (GetKeyState(0x11) < 0),
        .alt = (GetKeyState(0x12) < 0),
        .super = (GetKeyState(0x5B) < 0) or (GetKeyState(0x5C) < 0),
    };
}

fn mapVirtualKey(vk: WPARAM, lparam: LPARAM) window_sdk.KeyCode {
    const scancode: UINT = @intCast((lparam >> 16) & 0xFF);
    const extended: bool = ((lparam >> 24) & 1) != 0;

    return switch (vk) {
        'A'...'Z' => @enumFromInt(@intFromEnum(window_sdk.KeyCode.a) + (vk - 'A')),
        '0'...'9' => @enumFromInt(@intFromEnum(window_sdk.KeyCode.num0) + (vk - '0')),
        0x70...0x7B => @enumFromInt(@intFromEnum(window_sdk.KeyCode.f1) + (vk - 0x70)),
        0x1B => .escape,
        0x09 => .tab,
        0x14 => .caps_lock,
        0x10 => if (MapVirtualKeyW(scancode, 3) == 0xA1) .right_shift else .left_shift,
        0x11 => if (extended) .right_ctrl else .left_ctrl,
        0x12 => if (extended) .right_alt else .left_alt,
        0x20 => .space,
        0x0D => .enter,
        0x08 => .backspace,
        0x2D => .insert,
        0x2E => .delete,
        0x24 => .home,
        0x23 => .end,
        0x21 => .page_up,
        0x22 => .page_down,
        0x25 => .left,
        0x27 => .right,
        0x26 => .up,
        0x28 => .down,
        0xBD => .minus,
        0xBB => .equal,
        0xDB => .left_bracket,
        0xDD => .right_bracket,
        0xDC => .backslash,
        0xBA => .semicolon,
        0xDE => .apostrophe,
        0xC0 => .grave,
        0xBC => .comma,
        0xBE => .period,
        0xBF => .slash,
        else => .unknown,
    };
}

fn mapCursorResource(shape: window_sdk.CursorShape) usize {
    return switch (shape) {
        .arrow => 32512,
        .ibeam => 32513,
        .hand => 32649,
        .crosshair => 32515,
        .resize_ns => 32645,
        .resize_ew => 32644,
        .resize_nesw => 32643,
        .resize_nwse => 32642,
        .hidden => 32512,
    };
}

fn setCursorVisible(plat: *Win32Platform, visible: bool) void {
    if (plat.cursor_visible == visible) return;
    plat.cursor_visible = visible;
    if (visible) {
        while (ShowCursor(1) < 0) {}
    } else {
        while (ShowCursor(0) >= 0) {}
    }
}

fn updateClipRect(hwnd: HWND, capture: bool) void {
    if (!capture) {
        _ = ClipCursor(null);
        return;
    }
    var rc: RECT = undefined;
    if (GetClientRect(hwnd, &rc) == 0) return;
    var tl: POINT = .{ .x = rc.left, .y = rc.top };
    var br: POINT = .{ .x = rc.right, .y = rc.bottom };
    _ = ClientToScreen(hwnd, &tl);
    _ = ClientToScreen(hwnd, &br);
    const screen_rc: RECT = .{ .left = tl.x, .top = tl.y, .right = br.x, .bottom = br.y };
    _ = ClipCursor(&screen_rc);
}

fn handleRawMouse(slot: *WindowSlot, lparam: LPARAM) void {
    const raw_handle: HRAWINPUT = @ptrFromInt(@as(usize, @bitCast(lparam)));
    var size: UINT = @sizeOf(RAWINPUT);
    var data: RAWINPUT = undefined;
    const read = GetRawInputData(raw_handle, RID_INPUT, &data, &size, @sizeOf(RAWINPUTHEADER));
    if (read == std.math.maxInt(UINT) or data.header.dwType != RIM_TYPEMOUSE) return;
    if ((data.mouse.usFlags & MOUSE_MOVE_ABSOLUTE) != 0) return;

    slot.mouse_delta.dx += @floatFromInt(data.mouse.lLastX);
    slot.mouse_delta.dy += @floatFromInt(data.mouse.lLastY);
}

fn handleUtf16Char(st: *WindowState, slot: *WindowSlot, unit: u16) void {
    if (unit >= 0xD800 and unit <= 0xDBFF) {
        slot.high_surrogate = unit;
        return;
    }
    var cp: u32 = unit;
    if (unit >= 0xDC00 and unit <= 0xDFFF) {
        if (slot.high_surrogate != 0) {
            const hi: u32 = slot.high_surrogate - 0xD800;
            const lo: u32 = unit - 0xDC00;
            cp = 0x10000 + ((hi << 10) | lo);
            slot.high_surrogate = 0;
        } else {
            return;
        }
    } else {
        slot.high_surrogate = 0;
    }
    if (cp >= 0x20 and cp != 0x7F) {
        st.char_queue.push(.{ .window = slot.entity, .codepoint = cp });
    }
}

fn pushMouseBtn(st: *WindowState, slot: *WindowSlot, btn: window_sdk.MouseButton, action: window_sdk.InputAction) void {
    st.mouse_queue.push(.{
        .window = slot.entity,
        .button = btn,
        .action = action,
        .mods = readModifiers(),
        .x = slot.cursor_pos.x,
        .y = slot.cursor_pos.y,
    });
}

fn wndProc(hwnd: HWND, msg: UINT, wparam: WPARAM, lparam: LPARAM) callconv(.winapi) LRESULT {
    const raw_ptr = GetWindowLongPtrW(hwnd, GWLP_USERDATA);
    if (raw_ptr == 0) return DefWindowProcW(hwnd, msg, wparam, lparam);
    const ctx: *WindowContext = @ptrFromInt(@as(usize, @bitCast(raw_ptr)));
    const st = ctx.state;
    const slot = ctx.slot;

    switch (msg) {
        WM_CLOSE => {
            slot.should_close = true;
            return 0;
        },
        WM_DESTROY => {
            slot.should_close = true;
            return 0;
        },
        WM_SIZE => {
            slot.minimized = (wparam == SIZE_MINIMIZED);
            if (slot.mouse_captured and slot.focused) updateClipRect(hwnd, true);
            return 0;
        },
        WM_SETFOCUS => {
            slot.focused = true;
            if (slot.mouse_captured) {
                _ = SetCapture(hwnd);
                updateClipRect(hwnd, true);
            }
            return 0;
        },
        WM_KILLFOCUS => {
            slot.focused = false;
            if (slot.mouse_captured) {
                slot.mouse_captured = false;
                _ = ReleaseCapture();
                _ = ClipCursor(null);
                if (st.platform_ctx) |p| setCursorVisible(@ptrCast(@alignCast(p)), true);
            }
            return 0;
        },
        WM_SETCURSOR => {
            if ((lparam & 0xFFFF) == HTCLIENT) {
                if (slot.mouse_captured or slot.cursor_shape == .hidden) {
                    _ = SetCursor(null);
                } else {
                    _ = SetCursor(LoadCursorW(null, mapCursorResource(slot.cursor_shape)));
                }
                return 1;
            }
            return DefWindowProcW(hwnd, msg, wparam, lparam);
        },
        WM_INPUT => {
            if (slot.focused) handleRawMouse(slot, lparam);
            return 0;
        },
        WM_KEYDOWN, WM_SYSKEYDOWN => {
            const key = mapVirtualKey(wparam, lparam);
            if (key != .unknown) {
                const is_repeat = ((lparam >> 30) & 1) != 0;
                st.key_queue.push(.{
                    .window = slot.entity,
                    .key = key,
                    .action = if (is_repeat) .repeat else .down,
                    .mods = readModifiers(),
                });
            }
            return 0;
        },
        WM_KEYUP, WM_SYSKEYUP => {
            const key = mapVirtualKey(wparam, lparam);
            if (key != .unknown) {
                st.key_queue.push(.{
                    .window = slot.entity,
                    .key = key,
                    .action = .up,
                    .mods = readModifiers(),
                });
            }
            return 0;
        },
        WM_CHAR => {
            handleUtf16Char(st, slot, @intCast(wparam & 0xFFFF));
            return 0;
        },
        WM_MOUSEMOVE => {
            const raw_x: i16 = @truncate(lparam & 0xFFFF);
            const raw_y: i16 = @truncate((lparam >> 16) & 0xFFFF);
            slot.cursor_pos = .{ .x = @floatFromInt(raw_x), .y = @floatFromInt(raw_y), .inside = true };
            return 0;
        },
        WM_LBUTTONDOWN => {
            pushMouseBtn(st, slot, .left, .down);
            return 0;
        },
        WM_LBUTTONUP => {
            pushMouseBtn(st, slot, .left, .up);
            return 0;
        },
        WM_RBUTTONDOWN => {
            pushMouseBtn(st, slot, .right, .down);
            return 0;
        },
        WM_RBUTTONUP => {
            pushMouseBtn(st, slot, .right, .up);
            return 0;
        },
        WM_MBUTTONDOWN => {
            pushMouseBtn(st, slot, .middle, .down);
            return 0;
        },
        WM_MBUTTONUP => {
            pushMouseBtn(st, slot, .middle, .up);
            return 0;
        },
        WM_XBUTTONDOWN => {
            const btn: window_sdk.MouseButton = if (((wparam >> 16) & 0xFFFF) == 1) .x1 else .x2;
            pushMouseBtn(st, slot, btn, .down);
            return 1;
        },
        WM_XBUTTONUP => {
            const btn: window_sdk.MouseButton = if (((wparam >> 16) & 0xFFFF) == 1) .x1 else .x2;
            pushMouseBtn(st, slot, btn, .up);
            return 1;
        },
        WM_MOUSEWHEEL => {
            const delta: i16 = @bitCast(@as(u16, @truncate((wparam >> 16) & 0xFFFF)));
            slot.scroll_delta.dy += @as(f32, @floatFromInt(delta)) / 120.0;
            return 0;
        },
        WM_MOUSEHWHEEL => {
            const delta: i16 = @bitCast(@as(u16, @truncate((wparam >> 16) & 0xFFFF)));
            slot.scroll_delta.dx += @as(f32, @floatFromInt(delta)) / 120.0;
            return 0;
        },
        else => return DefWindowProcW(hwnd, msg, wparam, lparam),
    }
}

pub fn initPlatform(st: *WindowState) bool {
    const alloc = st.alloc_api.stdAllocator();
    const hinst = GetModuleHandleW(null);
    const wc: WNDCLASSEXW = .{
        .lpfnWndProc = wndProc,
        .hInstance = hinst,
        .hCursor = LoadCursorW(null, 32512),
        .lpszClassName = CLASS_NAME,
    };
    const atom = RegisterClassExW(&wc);
    if (atom == 0) return false;

    const rid = [_]RAWINPUTDEVICE{.{
        .usUsagePage = 0x01,
        .usUsage = 0x02,
        .dwFlags = 0,
        .hwndTarget = null,
    }};
    _ = RegisterRawInputDevices(&rid, rid.len, @sizeOf(RAWINPUTDEVICE));

    const plat = alloc.create(Win32Platform) catch {
        _ = UnregisterClassW(CLASS_NAME, hinst);
        return false;
    };
    plat.* = .{
        .hinstance = hinst,
        .class_atom = atom,
        .cursor_visible = true,
    };
    st.platform_ctx = plat;
    return true;
}

pub fn deinitPlatform(st: *WindowState) void {
    const alloc = st.alloc_api.stdAllocator();
    for (&st.slots) |*slot| {
        if (slot.used) destroyWindow(st, slot);
    }
    const rid = [_]RAWINPUTDEVICE{.{
        .usUsagePage = 0x01,
        .usUsage = 0x02,
        .dwFlags = RIDEV_REMOVE,
        .hwndTarget = null,
    }};
    _ = RegisterRawInputDevices(&rid, rid.len, @sizeOf(RAWINPUTDEVICE));

    if (st.platform_ctx) |raw| {
        const plat: *Win32Platform = @ptrCast(@alignCast(raw));
        _ = UnregisterClassW(CLASS_NAME, plat.hinstance);
        alloc.destroy(plat);
        st.platform_ctx = null;
    }
}

pub fn pumpEvents() void {
    var msg: MSG = undefined;
    while (PeekMessageW(&msg, null, 0, 0, PM_REMOVE) != 0) {
        _ = TranslateMessage(&msg);
        _ = DispatchMessageW(&msg);
    }
}

pub fn createWindow(st: *WindowState, slot: *WindowSlot, desc: *const window_sdk.WindowDesc) bool {
    const plat: *Win32Platform = @ptrCast(@alignCast(st.platform_ctx orelse return false));
    const alloc = st.alloc_api.stdAllocator();

    const style: DWORD = if (desc.resizable)
        WS_OVERLAPPEDWINDOW
    else
        (WS_OVERLAPPEDWINDOW & ~(WS_THICKFRAME | WS_MAXIMIZEBOX));

    var rc: RECT = .{
        .left = 0,
        .top = 0,
        .right = @intCast(@max(desc.width, 1)),
        .bottom = @intCast(@max(desc.height, 1)),
    };
    _ = AdjustWindowRectEx(&rc, style, 0, 0);

    const title_w = std.unicode.utf8ToUtf16LeAllocZ(alloc, desc.title.atSlice()) catch return false;
    defer alloc.free(title_w);

    const ctx = alloc.create(WindowContext) catch return false;
    ctx.* = .{ .state = st, .slot = slot };

    const hwnd = CreateWindowExW(
        0,
        CLASS_NAME,
        title_w.ptr,
        style,
        CW_USEDEFAULT,
        CW_USEDEFAULT,
        rc.right - rc.left,
        rc.bottom - rc.top,
        null,
        null,
        plat.hinstance,
        null,
    ) orelse {
        alloc.destroy(ctx);
        return false;
    };

    _ = SetWindowLongPtrW(hwnd, GWLP_USERDATA, @bitCast(@intFromPtr(ctx)));
    slot.native_handle = @ptrCast(hwnd);
    slot.focused = true;

    if (desc.fullscreen) _ = setFullscreen(slot, true);
    if (desc.visible) _ = ShowWindow(hwnd, SW_SHOW);
    return true;
}

pub fn destroyWindow(st: *WindowState, slot: *WindowSlot) void {
    const alloc = st.alloc_api.stdAllocator();
    if (slot.mouse_captured) {
        _ = ReleaseCapture();
        _ = ClipCursor(null);
        if (st.platform_ctx) |p| setCursorVisible(@ptrCast(@alignCast(p)), true);
    }
    if (slot.native_handle) |raw_hwnd| {
        const hwnd: HWND = @ptrCast(raw_hwnd);
        const raw_ctx = GetWindowLongPtrW(hwnd, GWLP_USERDATA);
        _ = SetWindowLongPtrW(hwnd, GWLP_USERDATA, 0);
        _ = DestroyWindow(hwnd);
        if (raw_ctx != 0) {
            const ctx: *WindowContext = @ptrFromInt(@as(usize, @bitCast(raw_ctx)));
            alloc.destroy(ctx);
        }
    }
    slot.* = .{};
}

pub fn setTitle(st: *WindowState, slot: *WindowSlot, title: []const u8) bool {
    const hwnd: HWND = @ptrCast(slot.native_handle orelse return false);
    const alloc = st.alloc_api.stdAllocator();
    const title_w = std.unicode.utf8ToUtf16LeAllocZ(alloc, title) catch return false;
    defer alloc.free(title_w);
    return SetWindowTextW(hwnd, title_w.ptr) != 0;
}

pub fn setFullscreen(slot: *WindowSlot, enable: bool) bool {
    const hwnd: HWND = @ptrCast(slot.native_handle orelse return false);
    if (slot.fullscreen == enable) return true;

    if (enable) {
        slot.saved_style = @bitCast(@as(i32, @truncate(GetWindowLongPtrW(hwnd, GWL_STYLE))));
        slot.saved_ex_style = @bitCast(@as(i32, @truncate(GetWindowLongPtrW(hwnd, GWL_EXSTYLE))));
        var rc: RECT = undefined;
        _ = GetWindowRect(hwnd, &rc);
        slot.saved_rect = .{ rc.left, rc.top, rc.right - rc.left, rc.bottom - rc.top };

        const mon = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST) orelse return false;
        var mi: MONITORINFO = .{};
        if (GetMonitorInfoW(mon, &mi) == 0) return false;

        _ = SetWindowLongPtrW(hwnd, GWL_STYLE, @as(isize, @bitCast(@as(usize, slot.saved_style & ~WS_OVERLAPPEDWINDOW) | WS_POPUP | WS_VISIBLE)));
        _ = SetWindowPos(hwnd, null, mi.rcMonitor.left, mi.rcMonitor.top, mi.rcMonitor.right - mi.rcMonitor.left, mi.rcMonitor.bottom - mi.rcMonitor.top, SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
    } else {
        _ = SetWindowLongPtrW(hwnd, GWL_STYLE, @as(isize, @bitCast(@as(usize, slot.saved_style))));
        _ = SetWindowLongPtrW(hwnd, GWL_EXSTYLE, @as(isize, @bitCast(@as(usize, slot.saved_ex_style))));
        _ = SetWindowPos(hwnd, null, slot.saved_rect[0], slot.saved_rect[1], slot.saved_rect[2], slot.saved_rect[3], SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
    }
    slot.fullscreen = enable;
    return true;
}

pub fn getSurface(st: *const WindowState, slot: *const WindowSlot, out: *window_sdk.NativeSurface) bool {
    const plat: *const Win32Platform = @ptrCast(@alignCast(st.platform_ctx orelse return false));
    const hwnd: HWND = @ptrCast(slot.native_handle orelse return false);
    var rc: RECT = undefined;
    if (GetClientRect(hwnd, &rc) == 0) return false;
    const w: u32 = @intCast(@max(rc.right - rc.left, 0));
    const h: u32 = @intCast(@max(rc.bottom - rc.top, 0));
    const dpi = GetDpiForWindow(hwnd);
    out.* = .{
        .backend = .win32,
        .width = w,
        .height = h,
        .dpi_scale = if (dpi > 0) @as(f32, @floatFromInt(dpi)) / 96.0 else 1.0,
        .handle = .{ .win32 = .{
            .hwnd = @ptrCast(hwnd),
            .hinstance = if (plat.hinstance) |hinst| @ptrCast(hinst) else null,
        } },
    };
    return true;
}

pub fn setCursorShape(st: *WindowState, slot: *WindowSlot, shape: window_sdk.CursorShape) void {
    const plat: *Win32Platform = @ptrCast(@alignCast(st.platform_ctx orelse return));
    slot.cursor_shape = shape;
    if (!slot.mouse_captured) {
        setCursorVisible(plat, shape != .hidden);
        if (shape != .hidden) _ = SetCursor(LoadCursorW(null, mapCursorResource(shape)));
    }
}

pub fn setMouseCapture(st: *WindowState, slot: *WindowSlot, captured: bool) bool {
    const plat: *Win32Platform = @ptrCast(@alignCast(st.platform_ctx orelse return false));
    const hwnd: HWND = @ptrCast(slot.native_handle orelse return false);
    if (slot.mouse_captured == captured) return true;
    slot.mouse_captured = captured;
    slot.mouse_delta = .{ .dx = 0.0, .dy = 0.0 };
    if (captured) {
        _ = SetCapture(hwnd);
        updateClipRect(hwnd, true);
        setCursorVisible(plat, false);
        _ = SetCursor(null);
    } else {
        _ = ReleaseCapture();
        _ = ClipCursor(null);
        setCursorVisible(plat, slot.cursor_shape != .hidden);
    }
    return true;
}
