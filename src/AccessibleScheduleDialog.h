#pragma once
#include <windows.h>
#include <commdlg.h>
#include <vector>

// GetConsoleWindow can be a hidden message window under ConPTY. Never
// disable that window or an unrelated foreground application as dialog owner.
static HWND scheduleDialogOwner() {
    HWND console = GetConsoleWindow();
    if (IsWindowVisible(console)) return console;

    HWND active = GetForegroundWindow();
    wchar_t name[128] = {};
    if (IsWindowVisible(active) && GetClassNameW(active, name, 128) &&
        lstrcmpiW(name, L"CASCADIA_HOSTING_WINDOW_CLASS") == 0)
        return active;
    return nullptr;
}

// QB64 passes UTF-8 strings. Return the byte count, zero on Escape, or a
// negative Windows error code. Keep the game's working directory unchanged.
static int openScheduleDialog(const char *folder, char *result, int capacity) {
    std::vector<wchar_t> directory(32768), path(32768);
    if (!MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, folder, -1,
                             directory.data(), (int)directory.size()))
        return -(int)GetLastError();

    OPENFILENAMEW dialog = {};
    dialog.lStructSize = sizeof(dialog);
    dialog.hwndOwner = scheduleDialogOwner();
    dialog.lpstrTitle = L"Choose Schedule file";
    dialog.lpstrFilter = L"Schedule files (*.SCD)\0*.SCD\0All files (*.*)\0*.*\0";
    dialog.nFilterIndex = 1;
    dialog.lpstrInitialDir = directory.data();
    dialog.lpstrFile = path.data();
    dialog.nMaxFile = (DWORD)path.size();
    dialog.Flags = OFN_EXPLORER | OFN_NOCHANGEDIR | OFN_PATHMUSTEXIST | OFN_FILEMUSTEXIST;
    if (!GetOpenFileNameW(&dialog)) return -(int)CommDlgExtendedError();

    int bytes = WideCharToMultiByte(CP_UTF8, 0, path.data(), -1, result, capacity, nullptr, nullptr);
    if (!bytes) return -(int)GetLastError();
    return bytes - 1;
}
