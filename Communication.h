#pragma once

#ifdef _KERNEL_MODE
#include <ntddk.h>
#else
#include <windows.h>
#endif

// Уникальный тип устройства
#define ERAFOX_DEVICE_TYPE 0x00002242

// IOCTL коды
#define IOCTL_READ_MEMORY   CTL_CODE(ERAFOX_DEVICE_TYPE, 0x801, METHOD_BUFFERED, FILE_ANY_ACCESS)
#define IOCTL_WRITE_MEMORY  CTL_CODE(ERAFOX_DEVICE_TYPE, 0x802, METHOD_BUFFERED, FILE_ANY_ACCESS)

// Структура команды для драйвера
typedef struct _ERAFOX_COMMAND {
    ULONGLONG TargetPid;
    ULONGLONG Address;
    ULONGLONG Reserved;  // Не используется (было Buffer)
    SIZE_T    Size;
} ERAFOX_COMMAND, *PERAFOX_COMMAND;
