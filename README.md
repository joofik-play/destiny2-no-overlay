# Destiny 2 — FPS Fix Kit / No-Overlay Launcher (v3.1)

Simple open-source `.bat` launcher for **Destiny 2 (Steam)** by **joofik.play** featuring a dark obsidian & green UI and built-in Joofik taskbar icon (zero `.exe` files).
Temporarily hides Steam's heavy overlay files while you play and **silently restores everything when you exit** — with zero permanent changes to Steam or your PC.

- **Download latest release:** [Releases → v3.1](https://github.com/joofik-play/destiny2-no-overlay/releases/latest)
- **Discord community & support (EN / RU):** [discord.gg/UC67JCtq7r](https://discord.gg/UC67JCtq7r)

---

## 🇬🇧 English Guide

![Destiny 2 FPS Fix Kit v3.1 — Launcher](./launcher-en.png)

### What's New in v3.1
- **Dark obsidian & green UI + Joofik branding:** redesigned layout, crisp system typography, system summary card, sticky bottom **`▶ PLAY`** bar, and built-in Joofik taskbar icon (still a single open-source `.bat`, zero `.exe` files).
- **New `DIAGNOSTICS` tab (`Status` + `Frame Generation`):**
  - **Status:** detects GPU + real >4 GB VRAM, driver version, CPU, RAM, Windows build, and runs 4 live checks (Steam folder & write access, overlay files, NVIDIA Smooth Motion profile, running processes), with a one-click **Copy diagnostics** button for Discord support (automatically masks your Windows username).
  - **Frame Generation:** checks safe BattlEye-friendly frame generation options (NVIDIA Smooth Motion, AMD AFMF, Windows HAGS, NVIDIA App, Lossless Scaling) with an input-lag note comparing Smooth Motion vs Lossless Scaling.
- **Clear Steam folder hint + auto-fix:** clarifies to pick the main Steam folder (`steam.exe`), not the Destiny 2 game folder, and automatically walks up to the Steam root if a subfolder is selected.
- **~3x faster startup & responsive buttons:** registry-first GPU/VRAM detection, deferred diagnostics loading, and instant button feedback on rechecks.

| Diagnostics — Status | Diagnostics — Frame Generation |
| :---: | :---: |
| ![Diagnostics Status](./diag-en.png) | ![Diagnostics Frame Generation](./framegen-en.png) |

### 3-Step Quick Start
1. Download **`Destiny2-FPS-Fix-Kit.bat`** from [Releases](https://github.com/joofik-play/destiny2-no-overlay/releases/latest).
2. Double-click to run *(if Windows SmartScreen shows a warning on first launch, click **More info → Run anyway** — it is a plain text `.bat` script, and you can inspect every line in Notepad or right here on GitHub first)*.
3. Confirm your main Steam folder (`steam.exe`), click **`▶ PLAY`**, and keep the minimized launcher window open while you play.

### What It Does & Safety
- **Hides Steam Overlay cleanly:** Temporarily moves the 8 Steam overlay hook files into `overlay_backup` inside your Steam folder, then starts Steam with `-noverifyfiles` and Destiny 2 (non-elevated so Discord hotkeys keep working).
- **Silent auto-restore on exit:** Watches the Destiny 2 process and quietly moves all 8 overlay files back as soon as you exit — Steam does not restart or blink.
- **Manual rollback anytime:** If your PC restarts mid-game, click **Restore overlay** in the launcher (or start Steam normally once).
- **Optional NVIDIA Smooth Motion bug fix (RTX 40 / 50):** Auto-detects your GPU. Non-RTX 40/50 GPUs (`AMD`, `Intel`, older `NVIDIA`) automatically disable this checkbox so you never have to guess. On RTX 40/50, it stays unchecked unless you opt in to clear stuck frame-limiter keys (`MaxPreRenderedFrames` / `LowLatency_CPL`) in the NVIDIA `Destiny 2` driver profile.
- **BattlEye safe & zero bloat:** Destiny 2 game files, BattlEye anti-cheat, Steam `.vdf` configs, mouse settings (`cvars.xml`), and Desktop shortcuts are never touched.

---

## 🇷🇺 Русская инструкция

### Что нового в v3.1
- **Новый тёмный чёрно-зелёный дизайн и иконка Joofik:** обновлённая раскладка, сводка системы, нижняя панель с кнопкой **`▶ ИГРАТЬ`** (`▶ PLAY`) и встроенная иконка Joofik в панели задач (по-прежнему один открытый `.bat` без `.exe`).
- **Новая вкладка `ДИАГНОСТИКА` (`DIAGNOSTICS`):**
  - **Состояние (`Status`):** определяет видеокарту с реальным объёмом VRAM, драйвер, процессор, ОЗУ, сборку Windows и прогоняет 4 проверки (папка Steam и права записи, файлы оверлея, профиль NVIDIA, процессы). Кнопка **«Копировать диагностику»** скрывает имя пользователя Windows для безопасной отправки в Discord.
  - **Генерация кадров (`Frame Generation`):** проверяет безопасные для BattlEye варианты генерации кадров (NVIDIA Smooth Motion, AMD AFMF, HAGS, NVIDIA App, Lossless Scaling) с подсказкой по задержке ввода (input lag).
- **Понятная подсказка по папке Steam:** сразу видно, что нужна папка самого Steam (`steam.exe`), а не папка игры Destiny 2; при выборе подпапки игры лаунчер сам переключится на корень Steam.
- **Запуск почти в 3 раза быстрее:** видеокарта и VRAM читаются из реестра без задержки WMI, а кнопки проверки сразу показывают статус работы.

### Запуск за 3 шага
1. Скачай **`Destiny2-FPS-Fix-Kit.bat`** со страницы [Releases](https://github.com/joofik-play/destiny2-no-overlay/releases/latest).
2. Запусти файл двойным кликом *(если Windows SmartScreen покажет предупреждение, нажми «Подробнее» → «Выполнить в любом случае» — внутри нет `.exe`, весь код открывается прямо здесь на GitHub или в Блокноте)*.
3. Укажи папку самого Steam (`steam.exe`), нажми **`▶ ИГРАТЬ`** и не закрывай свёрнутое окно лаунчера, пока играешь.

### Как работает и безопасность
- **Временно прячет оверлей Steam:** перед запуском переносит 8 скрытых файлов оверлея в папку `overlay_backup` внутри Steam, запускает Steam с ключом `-noverifyfiles` и сразу открывает Destiny 2 (от обычного пользователя, чтобы работали клавиши Discord).
- **Тихий автовозврат после выхода:** следит за игрой и через пару секунд после выхода из Destiny 2 тихо возвращает все файлы обратно — Steam не закрывается и не мигает.
- **Ручной откат:** если компьютер выключился во время игры, просто нажми кнопку **«Вернуть оверлей»** в лаунчере (или один раз запусти обычный ярлык Steam).
- **Опциональный фикс NVIDIA Smooth Motion (RTX 40 / 50):** лаунчер сам определяет видеокарту. На `AMD`, `Intel` и старых `NVIDIA` галочка блокируется автоматически. На RTX 40/50 она по умолчанию выключена и нужна только тем, кто играет с генерацией кадров и ловит просадки FPS.
- **BattlEye safe и ничего лишнего:** файлы Destiny 2, античит BattlEye, конфиги Steam (`.vdf`), мышь (`cvars.xml`) и ярлыки на Рабочем столе не трогаются.

---

Author / Автор: **joofik.play** — [Join Discord](https://discord.gg/UC67JCtq7r)
