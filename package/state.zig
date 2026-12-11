const std = @import("std");
const sdk = @import("sdk");
const window_sdk = @import("window_sdk");

pub const MAX_WINDOWS: usize = 16;
pub const MAX_KEY_EVENTS: usize = 256;
pub const MAX_MOUSE_EVENTS: usize = 256;
pub const MAX_CHAR_EVENTS: usize = 256;

/// Фиксированный кольцевой буфер событий ввода без аллокаций на кадр.
pub fn RingQueue(comptime T: type, comptime capacity: usize) type {
    return struct {
        const Self = @This();

        buf: [capacity]T = undefined,
        head: usize = 0,
        tail: usize = 0,
        count: usize = 0,

        pub fn push(self: *Self, item: T) void {
            if (self.count == capacity) {
                self.head = (self.head + 1) % capacity;
                self.count -= 1;
            }
            self.buf[self.tail] = item;
            self.tail = (self.tail + 1) % capacity;
            self.count += 1;
        }

        pub fn pop(self: *Self) ?T {
            if (self.count == 0) return null;
            const item = self.buf[self.head];
            self.head = (self.head + 1) % capacity;
            self.count -= 1;
            return item;
        }

        pub fn clear(self: *Self) void {
            self.head = 0;
            self.tail = 0;
            self.count = 0;
        }
    };
}

/// Внутренний слот одного окна в `WindowState`.
pub const WindowSlot = struct {
    used: bool = false,
    entity: sdk.EntityID = .empty,
    native_handle: ?*anyopaque = null,
    should_close: bool = false,
    focused: bool = false,
    minimized: bool = false,
    fullscreen: bool = false,
    mouse_captured: bool = false,
    cursor_shape: window_sdk.CursorShape = .arrow,
    cursor_pos: window_sdk.CursorPos = .{ .x = 0.0, .y = 0.0, .inside = false },
    mouse_delta: window_sdk.MouseDelta = .{ .dx = 0.0, .dy = 0.0 },
    scroll_delta: window_sdk.MouseDelta = .{ .dx = 0.0, .dy = 0.0 },
    saved_style: u32 = 0,
    saved_ex_style: u32 = 0,
    saved_rect: [4]i32 = .{ 0, 0, 1280, 720 },
    high_surrogate: u16 = 0,
};

/// Полное состояние пакета `window` (без глобальных переменных ОС).
pub const WindowState = struct {
    pub const Self = @This();

    alloc_api: sdk.AllocatorApi,
    platform_ctx: ?*anyopaque,
    next_entity_index: u32,
    slots: [MAX_WINDOWS]WindowSlot,
    key_queue: RingQueue(window_sdk.KeyEvent, MAX_KEY_EVENTS),
    mouse_queue: RingQueue(window_sdk.MouseButtonEvent, MAX_MOUSE_EVENTS),
    char_queue: RingQueue(window_sdk.CharEvent, MAX_CHAR_EVENTS),

    pub fn initEmpty(alloc_api: sdk.AllocatorApi) Self {
        return .{
            .alloc_api = alloc_api,
            .platform_ctx = null,
            .next_entity_index = 1,
            .slots = @splat(.{}),
            .key_queue = .{},
            .mouse_queue = .{},
            .char_queue = .{},
        };
    }

    pub fn allocSlot(self: *Self) ?*WindowSlot {
        for (&self.slots) |*slot| {
            if (slot.used) continue;
            const raw_index = self.next_entity_index;
            self.next_entity_index +%= 1;
            if (self.next_entity_index == 0 or self.next_entity_index == sdk.EntityID.INVALID_INDEX) {
                self.next_entity_index = 1;
            }
            slot.* = .{
                .used = true,
                .entity = .{ .index = raw_index, .generation = 1 },
            };
            return slot;
        }
        return null;
    }

    pub fn findSlot(self: *Self, entity: sdk.EntityID) ?*WindowSlot {
        if (!entity.isValid()) return null;
        for (&self.slots) |*slot| {
            if (slot.used and slot.entity.eql(entity)) return slot;
        }
        return null;
    }

    pub fn findSlotConst(self: *const Self, entity: sdk.EntityID) ?*const WindowSlot {
        if (!entity.isValid()) return null;
        for (&self.slots) |*slot| {
            if (slot.used and slot.entity.eql(entity)) return slot;
        }
        return null;
    }
};
