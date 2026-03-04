#define _KERNEL_MODE
#include "Communication.h"

UNICODE_STRING DeviceName = RTL_CONSTANT_STRING(L"\\Device\\ErafoxProtocolV12");
UNICODE_STRING SymbolicLink = RTL_CONSTANT_STRING(L"\\DosDevices\\ErafoxGate");

// Прототип недокументированной функции
extern "C" NTSTATUS NTAPI MmCopyVirtualMemory(
    PEPROCESS SourceProcess,
    PVOID SourceAddress,
    PEPROCESS TargetProcess,
    PVOID TargetAddress,
    SIZE_T BufferSize,
    KPROCESSOR_MODE PreviousMode,
    PSIZE_T ReturnSize
);

// Обработчик Create/Close
NTSTATUS CreateCloseHandler(PDEVICE_OBJECT DeviceObject, PIRP Irp) {
    UNREFERENCED_PARAMETER(DeviceObject);
    
    Irp->IoStatus.Status = STATUS_SUCCESS;
    Irp->IoStatus.Information = 0;
    IoCompleteRequest(Irp, IO_NO_INCREMENT);
    
    return STATUS_SUCCESS;
}

// Обработчик IOCTL
NTSTATUS IoControlHandler(PDEVICE_OBJECT DeviceObject, PIRP Irp) {
    UNREFERENCED_PARAMETER(DeviceObject);
    
    PIO_STACK_LOCATION stack = IoGetCurrentIrpStackLocation(Irp);
    NTSTATUS status = STATUS_INVALID_DEVICE_REQUEST;
    SIZE_T bytesProcessed = 0;
    
    ULONG inputLength = stack->Parameters.DeviceIoControl.InputBufferLength;
    ULONG outputLength = stack->Parameters.DeviceIoControl.OutputBufferLength;
    
    // Проверка минимального размера
    if (inputLength < sizeof(ERAFOX_COMMAND)) {
        status = STATUS_BUFFER_TOO_SMALL;
        goto complete;
    }
    
    PERAFOX_COMMAND cmd = (PERAFOX_COMMAND)Irp->AssociatedIrp.SystemBuffer;
    
    switch (stack->Parameters.DeviceIoControl.IoControlCode) {
        
        case IOCTL_WRITE_MEMORY: {
            // Проверка: есть ли данные после структуры?
            if (inputLength < sizeof(ERAFOX_COMMAND) + cmd->Size) {
                status = STATUS_BUFFER_TOO_SMALL;
                DbgPrint("erafox: Buffer too small for write\n");
                break;
            }
            
            // Проверка размера
            if (cmd->Size == 0 || cmd->Size > 0x1000) {
                status = STATUS_INVALID_PARAMETER;
                DbgPrint("erafox: Invalid size: %zu\n", cmd->Size);
                break;
            }
            
            PEPROCESS targetProc;
            status = PsLookupProcessByProcessId((HANDLE)cmd->TargetPid, &targetProc);
            if (!NT_SUCCESS(status)) {
                DbgPrint("erafox: Process PID %llu not found\n", cmd->TargetPid);
                break;
            }
            
            // Данные идут сразу после структуры
            PVOID dataToWrite = (PVOID)((PUCHAR)cmd + sizeof(ERAFOX_COMMAND));
            
            status = MmCopyVirtualMemory(
                PsGetCurrentProcess(),
                dataToWrite,
                targetProc,
                (PVOID)cmd->Address,
                cmd->Size,
                KernelMode,
                &bytesProcessed
            );
            
            ObDereferenceObject(targetProc);
            
            if (NT_SUCCESS(status)) {
                DbgPrint("erafox: Wrote %zu bytes to 0x%llx in PID %llu\n", 
                         bytesProcessed, cmd->Address, cmd->TargetPid);
            } else {
                DbgPrint("erafox: MmCopyVirtualMemory failed: 0x%08X\n", status);
            }
            break;
        }
        
        case IOCTL_READ_MEMORY: {
            // Проверка выходного буфера
            if (outputLength < sizeof(ERAFOX_COMMAND) + cmd->Size) {
                status = STATUS_BUFFER_TOO_SMALL;
                DbgPrint("erafox: Output buffer too small\n");
                break;
            }
            
            if (cmd->Size == 0 || cmd->Size > 0x1000) {
                status = STATUS_INVALID_PARAMETER;
                break;
            }
            
            PEPROCESS targetProc;
            status = PsLookupProcessByProcessId((HANDLE)cmd->TargetPid, &targetProc);
            if (!NT_SUCCESS(status)) {
                DbgPrint("erafox: Process PID %llu not found\n", cmd->TargetPid);
                break;
            }
            
            // Данные пишем после структуры
            PVOID outputData = (PVOID)((PUCHAR)cmd + sizeof(ERAFOX_COMMAND));
            
            status = MmCopyVirtualMemory(
                targetProc,
                (PVOID)cmd->Address,
                PsGetCurrentProcess(),
                outputData,
                cmd->Size,
                KernelMode,
                &bytesProcessed
            );
            
            ObDereferenceObject(targetProc);
            
            if (NT_SUCCESS(status)) {
                DbgPrint("erafox: Read %zu bytes from 0x%llx in PID %llu\n",
                         bytesProcessed, cmd->Address, cmd->TargetPid);
            }
            break;
        }
        
        default:
            status = STATUS_INVALID_DEVICE_REQUEST;
            DbgPrint("erafox: Unknown IOCTL: 0x%08X\n", 
                     stack->Parameters.DeviceIoControl.IoControlCode);
    }
    
complete:
    Irp->IoStatus.Status = status;
    Irp->IoStatus.Information = NT_SUCCESS(status) ? bytesProcessed : 0;
    IoCompleteRequest(Irp, IO_NO_INCREMENT);
    return status;
}

// Unload
VOID DriverUnload(PDRIVER_OBJECT DriverObject) {
    IoDeleteSymbolicLink(&SymbolicLink);
    IoDeleteDevice(DriverObject->DeviceObject);
    DbgPrint("erafox: Driver unloaded\n");
}

// DriverEntry
extern "C" NTSTATUS DriverEntry(PDRIVER_OBJECT DriverObject, PUNICODE_STRING RegistryPath) {
    UNREFERENCED_PARAMETER(RegistryPath);
    
    NTSTATUS status;
    PDEVICE_OBJECT DeviceObject = NULL;
    
    DbgPrint("erafox: Loading driver...\n");
    
    // Создание устройства
    status = IoCreateDevice(
        DriverObject,
        0,
        &DeviceName,
        FILE_DEVICE_UNKNOWN,
        FILE_DEVICE_SECURE_OPEN,
        FALSE,
        &DeviceObject
    );
    
    if (!NT_SUCCESS(status)) {
        DbgPrint("erafox: IoCreateDevice failed: 0x%08X\n", status);
        return status;
    }
    
    // Создание symbolic link
    status = IoCreateSymbolicLink(&SymbolicLink, &DeviceName);
    if (!NT_SUCCESS(status)) {
        DbgPrint("erafox: IoCreateSymbolicLink failed: 0x%08X\n", status);
        IoDeleteDevice(DeviceObject);
        return status;
    }
    
    // Установка обработчиков
    DriverObject->MajorFunction[IRP_MJ_CREATE] = CreateCloseHandler;
    DriverObject->MajorFunction[IRP_MJ_CLOSE] = CreateCloseHandler;
    DriverObject->MajorFunction[IRP_MJ_DEVICE_CONTROL] = IoControlHandler;
    DriverObject->DriverUnload = DriverUnload;
    
    DeviceObject->Flags |= DO_BUFFERED_IO;
    DeviceObject->Flags &= ~DO_DEVICE_INITIALIZING;
    
    DbgPrint("erafox: Driver loaded successfully!\n");
    DbgPrint("erafox: Device: %wZ\n", &DeviceName);
    DbgPrint("erafox: SymLink: %wZ\n", &SymbolicLink);
    
    return STATUS_SUCCESS;
}
