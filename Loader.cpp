#include <windows.h>
#include <iostream>
#include <tlhelp32.h>
#include "Communication.h"

// Офсеты для Minecraft Entity (нужно найти через Cheat Engine)
#define OFFSET_ENTITY_WIDTH  0x60   // float
#define OFFSET_ENTITY_HEIGHT 0x64   // float

// Поиск процесса по имени
DWORD GetProcessIdByName(const char* processName) {
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return 0;
    
    PROCESSENTRY32 pe = { sizeof(PROCESSENTRY32) };
    if (Process32First(snap, &pe)) {
        do {
            if (_stricmp(pe.szExeFile, processName) == 0) {
                CloseHandle(snap);
                return pe.th32ProcessID;
            }
        } while (Process32Next(snap, &pe));
    }
    CloseHandle(snap);
    return 0;
}

// Чтение памяти через драйвер
template<typename T>
bool ReadMemory(HANDLE hDriver, DWORD pid, uintptr_t address, T* output) {
    struct {
        ERAFOX_COMMAND cmd;
        T data;
    } buffer = { 0 };
    
    buffer.cmd.TargetPid = (ULONGLONG)pid;
    buffer.cmd.Address = address;
    buffer.cmd.Size = sizeof(T);
    
    DWORD bytesReturned;
    if (!DeviceIoControl(hDriver, IOCTL_READ_MEMORY,
                         &buffer, sizeof(ERAFOX_COMMAND),
                         &buffer, sizeof(buffer),
                         &bytesReturned, nullptr)) {
        return false;
    }
    
    *output = buffer.data;
    return true;
}

// Запись памяти через драйвер
template<typename T>
bool WriteMemory(HANDLE hDriver, DWORD pid, uintptr_t address, T value) {
    struct {
        ERAFOX_COMMAND cmd;
        T data;
    } input;
    
    input.cmd.TargetPid = (ULONGLONG)pid;
    input.cmd.Address = address;
    input.cmd.Size = sizeof(T);
    input.data = value;
    
    DWORD bytesReturned;
    if (!DeviceIoControl(hDriver, IOCTL_WRITE_MEMORY,
                         &input, sizeof(input),
                         nullptr, 0,
                         &bytesReturned, nullptr)) {
        printf("[-] WriteMemory failed: %d\n", GetLastError());
        return false;
    }
    
    return true;
}

// Установка хитбокса
void SetHitbox(HANDLE hDriver, DWORD pid, uintptr_t entityAddr, float width, float height) {
    if (WriteMemory(hDriver, pid, entityAddr + OFFSET_ENTITY_WIDTH, width)) {
        WriteMemory(hDriver, pid, entityAddr + OFFSET_ENTITY_HEIGHT, height);
    }
}

int main() {
    printf("===========================================\n");
    printf("  erafox Minecraft Hitbox Modifier v1.0\n");
    printf("  tg: @erafox\n");
    printf("===========================================\n\n");
    
    // 1. Открытие драйвера
    printf("[*] Opening driver...\n");
    HANDLE hDriver = CreateFileA("\\\\.\\ErafoxGate",
                                  GENERIC_READ | GENERIC_WRITE,
                                  0, nullptr, OPEN_EXISTING, 0, nullptr);
    
    if (hDriver == INVALID_HANDLE_VALUE) {
        printf("[-] Driver not found! Error: %d\n", GetLastError());
        printf("[!] Make sure driver is loaded:\n");
        printf("    - Use kdmapper: kdmapper.exe Driver.sys\n");
        printf("    - Or enable testsigning and use sc.exe\n");
        system("pause");
        return 1;
    }
    printf("[+] Driver opened successfully!\n\n");
    
    // 2. Поиск процесса Minecraft
    printf("[*] Searching for javaw.exe...\n");
    DWORD pid = GetProcessIdByName("javaw.exe");
    
    if (!pid) {
        printf("[-] javaw.exe not found!\n");
        printf("[!] Please start Minecraft and try again\n");
        CloseHandle(hDriver);
        system("pause");
        return 1;
    }
    printf("[+] Found javaw.exe! PID: %d\n\n", pid);
    
    // 3. Получение адреса LocalPlayer
    printf("===========================================\n");
    printf("  IMPORTANT: Find LocalPlayer address!\n");
    printf("===========================================\n");
    printf("1. Open Cheat Engine\n");
    printf("2. Attach to javaw.exe (PID: %d)\n", pid);
    printf("3. Search for float value: 0.6 (Entity width)\n");
    printf("4. Move in game, search again\n");
    printf("5. Find the stable address\n");
    printf("6. Subtract 0x60 to get Entity base\n\n");
    
    printf("Enter LocalPlayer address (hex, e.g. 1A2B3C4D5E): ");
    uintptr_t localPlayer;
    scanf("%llx", &localPlayer);
    
    if (localPlayer == 0) {
        printf("[-] Invalid address!\n");
        CloseHandle(hDriver);
        system("pause");
        return 1;
    }
    
    printf("\n[+] LocalPlayer: 0x%llX\n", localPlayer);
    
    // Проверка чтения
    float currentWidth;
    if (ReadMemory(hDriver, pid, localPlayer + OFFSET_ENTITY_WIDTH, &currentWidth)) {
        printf("[+] Current width: %.2f (should be ~0.6)\n", currentWidth);
        if (currentWidth < 0.1f || currentWidth > 10.0f) {
            printf("[!] WARNING: Unusual value! Address might be wrong\n");
        }
    } else {
        printf("[-] Failed to read memory! Check address\n");
        CloseHandle(hDriver);
        system("pause");
        return 1;
    }
    
    printf("\n===========================================\n");
    printf("  Controls:\n");
    printf("===========================================\n");
    printf("  UP    - Increase hitbox (+0.2)\n");
    printf("  DOWN  - Decrease hitbox (-0.2)\n");
    printf("  LEFT  - Reset to default (0.6)\n");
    printf("  ESC   - Exit\n");
    printf("===========================================\n\n");
    
    float targetWidth = currentWidth;
    float targetHeight = 1.8f;  // Default player height
    
    while (true) {
        if (GetAsyncKeyState(VK_UP) & 1) {
            targetWidth += 0.2f;
            if (targetWidth > 5.0f) targetWidth = 5.0f;
            
            SetHitbox(hDriver, pid, localPlayer, targetWidth, targetHeight);
            printf("[+] Hitbox: %.2f x %.2f\n", targetWidth, targetHeight);
        }
        
        if (GetAsyncKeyState(VK_DOWN) & 1) {
            targetWidth -= 0.2f;
            if (targetWidth < 0.1f) targetWidth = 0.1f;
            
            SetHitbox(hDriver, pid, localPlayer, targetWidth, targetHeight);
            printf("[-] Hitbox: %.2f x %.2f\n", targetWidth, targetHeight);
        }
        
        if (GetAsyncKeyState(VK_LEFT) & 1) {
            targetWidth = 0.6f;
            targetHeight = 1.8f;
            
            SetHitbox(hDriver, pid, localPlayer, targetWidth, targetHeight);
            printf("[=] Hitbox reset: %.2f x %.2f\n", targetWidth, targetHeight);
        }
        
        if (GetAsyncKeyState(VK_ESCAPE) & 1) {
            printf("\n[*] Exiting...\n");
            
            // Восстановление дефолтных значений
            SetHitbox(hDriver, pid, localPlayer, 0.6f, 1.8f);
            printf("[+] Hitbox restored to default\n");
            break;
        }
        
        Sleep(50);
    }
    
    CloseHandle(hDriver);
    printf("[*] Goodbye!\n");
    system("pause");
    return 0;
}
