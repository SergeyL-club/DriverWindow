# DriverWindow

Пакет управления окнами ОС, нативными поверхностями вывода и очередями событий ввода для ECS-ядра **DriverCore** на **Zig 0.16.0**.

## Возможности

- Создание и управление окнами (`WindowApi.create`, `destroy`, `setTitle`, `setFullscreen`, `shouldClose`, `isFocused`, `isMinimized`).
- Получение нативного хэндла поверхности (`NativeSurface`: Win32 `HWND`/`HINSTANCE`, Wayland/X11/Cocoa) для графических бэкендов.
- Буферизованные очереди событий ввода без аллокаций в кадре (`pollKey`, `pollMouseButton`, `pollChar` с поддержкой UTF-32).
- Управление курсором, относительной дельтой мыши (`takeMouseDelta`, `takeScrollDelta`) и захватом курсора (`setMouseCapture`).

## Структура

| Путь | Назначение |
| --- | --- |
| `package/sdk/root.zig` | Плоский C-ABI контракт (`WindowApi`, `WindowDesc`, `KeyCode`, `MouseButton`, `NativeSurface`) |
| `package/backend/` | Платформенные реализации (`win32.zig`, `stub.zig`) |
| `package/state.zig` | Хранилище слотов окон, очереди событий и состояние ввода |
| `package/main.zig` | Точка входа динамического пакета (`window.dll`), регистрация фазы `Input` и системы `window.pump` |

## Сборка и подключение

Требуется **Zig 0.16.0** и зависимость `driver_core`.

```powershell
# Сборка window.dll
zig build -Doptimize=ReleaseFast

# Подключение в зависимом проекте
zig fetch --save "git+https://github.com"
```

В `build.zig` потребителя:

```zig
const window_dep = b.dependency("driver_window", .{ .target = target, .optimize = optimize });
const window_sdk_mod = window_dep.module("sdk");
const window_lib = window_dep.artifact("window");
```

## Лицензия

Все права защищены. Условия использования указаны в файле `LICENSE`.
