# 🎮 Erafox Minecraft Hitbox Modifier

Kernel-mode драйвер для модификации хитбоксов в Minecraft (для образовательных целей).

![Status](https://img.shields.io/badge/status-ready-brightgreen)
![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-blue)
![License](https://img.shields.io/badge/license-Educational-orange)

## ⚡ Быстрый старт

### Вариант 1: Автоматическая сборка (Рекомендуется)

1. **Fork этот репозиторий**
2. **Перейди в Actions → Build Erafox Driver**
3. **Нажми "Run workflow"**
4. **Подожди 10-15 минут**
5. **Скачай Driver.sys из Artifacts**

### Вариант 2: Ручная сборка

Требуется Windows Driver Kit (WDK):

```bash
# Собрать loader
build_loader.bat

# Собрать driver (требует WDK)
build_driver.bat
```

## 📦 Что включено

- ✅ **Loader.exe** - Готов к использованию (449 KB)
- ✅ **Driver.cpp** - Исходный код kernel драйвера
- ✅ **GitHub Actions** - Автоматическая сборка
- ✅ **Документация** - Полные инструкции

## 🚀 Использование

### 1. Установка драйвера

```bash
# Запусти от Администратора
install_driver.bat
```

Выбери метод установки:
- **Option 2**: kdmapper (рекомендуется)
- **Option 1**: Service Manager (требует test signing)

### 2. Поиск адреса LocalPlayer

1. Запусти Minecraft Java Edition
2. Открой Cheat Engine
3. Attach к `javaw.exe`
4. Найди float значение: `0.6` (ширина игрока)
5. Двигайся в игре, повтори поиск
6. Найди стабильный адрес
7. Вычти `0x60` для получения базы Entity

### 3. Запуск

```bash
# Запусти loader
run.bat
```

Введи адрес LocalPlayer и используй:
- `↑` - Увеличить хитбокс (+0.2)
- `↓` - Уменьшить хитбокс (-0.2)
- `←` - Сбросить на дефолт (0.6)
- `ESC` - Выход

## 📁 Структура проекта

```
erafox-minecraft-hitbox/
├── .github/workflows/
│   └── build-driver.yml    # Автосборка на GitHub
├── Communication.h          # Общие структуры
├── Driver.cpp              # Kernel драйвер
├── Loader.cpp              # User приложение
├── Loader.exe              # ✅ Готов!
├── build_loader.bat        # Собрать loader
├── build_driver.bat        # Собрать driver
├── install_driver.bat      # Установить driver
└── run.bat                 # Запустить loader
```

## 🔧 Требования

### Для использования:
- Windows 10/11 (64-bit)
- Minecraft Java Edition
- Cheat Engine (для поиска адресов)
- Administrator права

### Для сборки драйвера:
- Visual Studio 2019/2022
- Windows Driver Kit (WDK)
- Windows SDK

**Или используй GitHub Actions** - WDK не нужен!

## 🎯 Совместимость с Minecraft

Драйвер работает со **всеми версиями** Minecraft Java Edition:
- ✅ 1.8.x (популярная для PvP)
- ✅ 1.12.x (популярная для модов)
- ✅ 1.16.x
- ✅ 1.19.x
- ✅ 1.20.x

**Примечание:** Офсеты могут отличаться между версиями. Используй Cheat Engine для поиска правильных адресов.

### Стандартные офсеты:
```cpp
Entity + 0x60 = width  (float)
Entity + 0x64 = height (float)
```

## ⚠️ Важно

- 🎓 **Только для образовательных целей**
- 🚫 **Не используй на публичных серверах** (риск бана)
- 🛡️ **Античиты детектят** модификации памяти
- ⚖️ **Используй на свой риск**

### Безопасно на:
- ✅ Singleplayer
- ✅ Локальные серверы
- ✅ Свои серверы

### Детектится на:
- ❌ Hypixel
- ❌ Mineplex
- ❌ Cubecraft
- ❌ Большинство публичных серверов

## 📚 Документация

- [QUICK_GUIDE.txt](QUICK_GUIDE.txt) - Краткая инструкция
- [SETUP_GUIDE.txt](SETUP_GUIDE.txt) - Полная инструкция
- [GITHUB_SETUP.txt](GITHUB_SETUP.txt) - Настройка автосборки
- [MINECRAFT_VERSIONS.txt](MINECRAFT_VERSIONS.txt) - Совместимость версий
- [README_RU.txt](README_RU.txt) - Русская документация

## 🔨 Сборка

### Loader (usermode)

```bash
# Автоматически определит компилятор (MinGW или MSVC)
build_loader.bat
```

### Driver (kernel mode)

**Вариант 1: GitHub Actions (рекомендуется)**
1. Fork репозиторий
2. Actions → Run workflow
3. Скачай Driver.sys

**Вариант 2: Локальная сборка**
```bash
# Требует WDK
build_driver.bat
```

## 🐛 Troubleshooting

### "Driver not found"
- Убедись что драйвер установлен: `install_driver.bat`
- Проверь DebugView для kernel логов

### "javaw.exe not found"
- Запусти Minecraft сначала
- Проверь имя процесса в Task Manager

### "Failed to read memory"
- Неправильный адрес LocalPlayer
- Используй Cheat Engine для поиска

### Драйвер не загружается
- Используй kdmapper (option 2)
- Или включи test signing (option 3)

## 📞 Контакты

**Telegram:** [@erafox](https://t.me/erafox)

Помощь с:
- Установкой и настройкой
- Поиском адресов
- Сборкой драйвера
- Troubleshooting

## 📄 License

Educational purposes only. Автор не несет ответственности за использование.

## 🌟 Features

- ✅ Kernel-mode драйвер (MmCopyVirtualMemory)
- ✅ Чтение и запись памяти процесса
- ✅ Модификация хитбоксов в реальном времени
- ✅ Удобный интерфейс с клавиатурным управлением
- ✅ Автоматический поиск javaw.exe
- ✅ Восстановление дефолтных значений при выходе
- ✅ GitHub Actions для автосборки
- ✅ Полная документация

## 🎓 Обучающие материалы

Этот проект демонстрирует:
- Разработку kernel-mode драйверов
- IOCTL коммуникацию между usermode и kernel
- Работу с памятью процессов
- Использование MmCopyVirtualMemory
- Reverse engineering игр
- GitHub Actions CI/CD

---

⭐ Если проект помог - поставь звезду!

Made with ❤️ by [@erafox](https://t.me/erafox)
