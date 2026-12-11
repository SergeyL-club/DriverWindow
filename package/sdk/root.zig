const sdk = @import("sdk");

const EntityID = sdk.EntityID;
const SliceViewConst = sdk.SliceViewConst;

/// Платформенный тип графической поверхности окна.
pub const SurfaceBackend = enum(u32) {
    none = 0,
    win32 = 1,
    wayland = 2,
    x11 = 3,
    macos = 4,
};

/// Данные поверхности Win32 (`HWND` + `HINSTANCE`).
pub const Win32Surface = extern struct {
    hwnd: ?*anyopaque,
    hinstance: ?*anyopaque,
};

/// Данные поверхности Wayland (`wl_display` + `wl_surface`).
pub const WaylandSurface = extern struct {
    display: ?*anyopaque,
    surface: ?*anyopaque,
};

/// Данные поверхности X11 (`Display*` + `Window`).
pub const X11Surface = extern struct {
    display: ?*anyopaque,
    window: u64,
};

/// Данные поверхности macOS (`CAMetalLayer` / `NSView`).
pub const MacosSurface = extern struct {
    metal_layer: ?*anyopaque,
};

/// Объединение платформенных дескрипторов поверхности.
pub const SurfaceHandle = extern union {
    win32: Win32Surface,
    wayland: WaylandSurface,
    x11: X11Surface,
    macos: MacosSurface,
};

/// Кроссплатформенное описание нативной поверхности окна для GPU-рендера.
pub const NativeSurface = extern struct {
    pub const Self = @This();

    /// Активный бэкенд поверхности.
    backend: SurfaceBackend,
    /// Ширина клиентской области в физических пикселях.
    width: u32,
    /// Высота клиентской области в физических пикселях.
    height: u32,
    /// Коэффициент масштабирования DPI (`1.0` = 96 DPI).
    dpi_scale: f32,
    /// Нативные дескрипторы окна ОС.
    handle: SurfaceHandle,

    /// Пустая неинициализированная поверхность.
    pub const empty: Self = .{
        .backend = .none,
        .width = 0,
        .height = 0,
        .dpi_scale = 1.0,
        .handle = .{ .win32 = .{ .hwnd = null, .hinstance = null } },
    };
};

/// Логический размер или координаты в пространстве окна.
pub const Extent2D = extern struct {
    width: u32,
    height: u32,
};

/// Позиция или смещение курсора/колёсика мыши.
pub const MouseDelta = extern struct {
    dx: f32,
    dy: f32,
};

/// Позиция курсора в клиентской области окна (в пикселях).
pub const CursorPos = extern struct {
    x: f32,
    y: f32,
    inside: bool,
};

/// Стандартные формы курсора ОС.
pub const CursorShape = enum(u32) {
    arrow = 0,
    ibeam = 1,
    hand = 2,
    crosshair = 3,
    resize_ns = 4,
    resize_ew = 5,
    resize_nesw = 6,
    resize_nwse = 7,
    hidden = 8,
};

/// Действие клавиши или кнопки мыши.
pub const InputAction = enum(u8) {
    up = 0,
    down = 1,
    repeat = 2,
};

/// Битовая маска активных модификаторов клавиатуры.
pub const KeyMods = packed struct(u8) {
    shift: bool = false,
    ctrl: bool = false,
    alt: bool = false,
    super: bool = false,
    _pad: u4 = 0,
};

/// Кнопки мыши.
pub const MouseButton = enum(u8) {
    left = 0,
    right = 1,
    middle = 2,
    x1 = 3,
    x2 = 4,
};

/// Коды клавиш клавиатуры (не зависят от раскладки ОС).
pub const KeyCode = enum(u16) {
    unknown = 0,

    a,
    b,
    c,
    d,
    e,
    f,
    g,
    h,
    i,
    j,
    k,
    l,
    m,
    n,
    o,
    p,
    q,
    r,
    s,
    t,
    u,
    v,
    w,
    x,
    y,
    z,

    num0,
    num1,
    num2,
    num3,
    num4,
    num5,
    num6,
    num7,
    num8,
    num9,

    f1,
    f2,
    f3,
    f4,
    f5,
    f6,
    f7,
    f8,
    f9,
    f10,
    f11,
    f12,

    escape,
    tab,
    caps_lock,
    left_shift,
    right_shift,
    left_ctrl,
    right_ctrl,
    left_alt,
    right_alt,
    space,
    enter,
    backspace,

    insert,
    delete,
    home,
    end,
    page_up,
    page_down,

    left,
    right,
    up,
    down,

    minus,
    equal,
    left_bracket,
    right_bracket,
    backslash,
    semicolon,
    apostrophe,
    grave,
    comma,
    period,
    slash,
};

/// Событие клавиши клавиатуры в очереди окна.
pub const KeyEvent = extern struct {
    window: EntityID,
    key: KeyCode,
    action: InputAction,
    mods: KeyMods,
};

/// Событие кнопки мыши в очереди окна.
pub const MouseButtonEvent = extern struct {
    window: EntityID,
    button: MouseButton,
    action: InputAction,
    mods: KeyMods,
    x: f32,
    y: f32,
};

/// Событие ввода символа Unicode (`UTF-32` codepoint) для текстовых полей UI.
pub const CharEvent = extern struct {
    window: EntityID,
    codepoint: u32,
};

/// Параметры создания нового окна.
pub const WindowDesc = extern struct {
    pub const Self = @This();

    /// Заголовок окна в UTF-8.
    title: SliceViewConst(u8),
    /// Начальная ширина клиентской области в пикселях.
    width: u32,
    /// Начальная высота клиентской области в пикселях.
    height: u32,
    /// Разрешить ли изменение размера окна пользователем.
    resizable: bool,
    /// Запускать ли сразу в полноэкранном режиме (borderless fullscreen).
    fullscreen: bool,
    /// Показывать ли окно сразу после создания.
    visible: bool,

    /// Стандартное изменяемое окно `1280x720`.
    pub const empty: Self = .{
        .title = .sliceOf("DriverCore"),
        .width = 1280,
        .height = 720,
        .resizable = true,
        .fullscreen = false,
        .visible = true,
    };
};

/// Кроссплатформенный C-ABI сервис управления окнами и вводом.
pub const WindowApi = extern struct {
    pub const Self = @This();

    ctx: ?*anyopaque,
    vtable: *const VTable,

    pub const VTable = extern struct {
        create: *const fn (ctx: ?*anyopaque, desc: *const WindowDesc) callconv(.c) EntityID,
        destroy: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) void,
        shouldClose: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) bool,
        setTitle: *const fn (ctx: ?*anyopaque, window: EntityID, title: SliceViewConst(u8)) callconv(.c) bool,
        setFullscreen: *const fn (ctx: ?*anyopaque, window: EntityID, fullscreen: bool) callconv(.c) bool,
        isFullscreen: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) bool,
        isFocused: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) bool,
        isMinimized: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) bool,
        getSurface: *const fn (ctx: ?*anyopaque, window: EntityID, out: *NativeSurface) callconv(.c) bool,
        pollKey: *const fn (ctx: ?*anyopaque, out: *KeyEvent) callconv(.c) bool,
        pollMouseButton: *const fn (ctx: ?*anyopaque, out: *MouseButtonEvent) callconv(.c) bool,
        pollChar: *const fn (ctx: ?*anyopaque, out: *CharEvent) callconv(.c) bool,
        getCursorPos: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) CursorPos,
        setCursorShape: *const fn (ctx: ?*anyopaque, window: EntityID, shape: CursorShape) callconv(.c) void,
        setMouseCapture: *const fn (ctx: ?*anyopaque, window: EntityID, captured: bool) callconv(.c) bool,
        isMouseCaptured: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) bool,
        takeMouseDelta: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) MouseDelta,
        takeScrollDelta: *const fn (ctx: ?*anyopaque, window: EntityID) callconv(.c) MouseDelta,
    };

    pub fn create(self: Self, desc: *const WindowDesc) ?EntityID {
        const id = self.vtable.create(self.ctx, desc);
        return if (id.isValid()) id else null;
    }

    pub fn destroy(self: Self, window: EntityID) void {
        self.vtable.destroy(self.ctx, window);
    }
    pub fn shouldClose(self: Self, window: EntityID) bool {
        return self.vtable.shouldClose(self.ctx, window);
    }
    pub fn setTitle(self: Self, window: EntityID, title: []const u8) bool {
        return self.vtable.setTitle(self.ctx, window, .sliceOf(title));
    }
    pub fn setFullscreen(self: Self, window: EntityID, fullscreen: bool) bool {
        return self.vtable.setFullscreen(self.ctx, window, fullscreen);
    }
    pub fn isFullscreen(self: Self, window: EntityID) bool {
        return self.vtable.isFullscreen(self.ctx, window);
    }
    pub fn isFocused(self: Self, window: EntityID) bool {
        return self.vtable.isFocused(self.ctx, window);
    }
    pub fn isMinimized(self: Self, window: EntityID) bool {
        return self.vtable.isMinimized(self.ctx, window);
    }

    pub fn getSurface(self: Self, window: EntityID) ?NativeSurface {
        var out: NativeSurface = .empty;
        return if (self.vtable.getSurface(self.ctx, window, &out)) out else null;
    }

    pub fn pollKey(self: Self) ?KeyEvent {
        var out: KeyEvent = undefined;
        return if (self.vtable.pollKey(self.ctx, &out)) out else null;
    }

    pub fn pollMouseButton(self: Self) ?MouseButtonEvent {
        var out: MouseButtonEvent = undefined;
        return if (self.vtable.pollMouseButton(self.ctx, &out)) out else null;
    }

    pub fn pollChar(self: Self) ?CharEvent {
        var out: CharEvent = undefined;
        return if (self.vtable.pollChar(self.ctx, &out)) out else null;
    }

    pub fn getCursorPos(self: Self, window: EntityID) CursorPos {
        return self.vtable.getCursorPos(self.ctx, window);
    }
    pub fn setCursorShape(self: Self, window: EntityID, shape: CursorShape) void {
        self.vtable.setCursorShape(self.ctx, window, shape);
    }
    pub fn setMouseCapture(self: Self, window: EntityID, captured: bool) bool {
        return self.vtable.setMouseCapture(self.ctx, window, captured);
    }
    pub fn isMouseCaptured(self: Self, window: EntityID) bool {
        return self.vtable.isMouseCaptured(self.ctx, window);
    }
    pub fn takeMouseDelta(self: Self, window: EntityID) MouseDelta {
        return self.vtable.takeMouseDelta(self.ctx, window);
    }
    pub fn takeScrollDelta(self: Self, window: EntityID) MouseDelta {
        return self.vtable.takeScrollDelta(self.ctx, window);
    }
};
