# Destiny 2 — No-Overlay Launcher (v3.0)

Simple open-source `.bat` launcher for **Destiny 2 (Steam)** by **joofik.play**.  
Temporarily hides Steam's heavy overlay files while you play and **silently restores everything when you exit** — with zero permanent changes to Steam or your PC.

- **Download latest release:** [Releases → v3.0](./releases/latest)
- **Discord community & support (EN / RU):** [discord.gg/UC67JCtq7r](https://discord.gg/UC67JCtq7r)

---

## 🇬🇧 English Guide

![Destiny 2 No-Overlay Launcher EN](./preview_en.png)

### 3-Step Quick Start
1. Download **`Destiny2-FPS-Fix-Kit.bat`** from [Releases](./releases/latest).
2. Double-click to run *(if Windows SmartScreen shows a warning on first launch, click **More info → Run anyway** — it is a plain text `.bat` script, and you can inspect every line in Notepad or right here on GitHub first)*.
3. Click **Play Destiny 2** and keep the minimized launcher window open while you play.

### What It Does & Safety
- **Hides Steam Overlay cleanly:** Temporarily moves the 8 Steam overlay hook files into `overlay_backup` inside your Steam folder, then starts Steam with `-noverifyfiles` and Destiny 2 (non-elevated so Discord hotkeys keep working).
- **Silent auto-restore on exit:** Watches the Destiny 2 process and quietly moves all 8 overlay files back as soon as you exit — Steam does not restart or blink.
- **Manual rollback anytime:** If your PC restarts mid-game, click **Restore overlay** in the launcher (or start Steam normally once).
- **Optional NVIDIA Smooth Motion bug fix (RTX 40 / 50):** Auto-detects your GPU. Non-RTX 40/50 GPUs (`AMD`, `Intel`, older `NVIDIA`) automatically disable this checkbox so you never have to guess. On RTX 40/50, it stays unchecked unless you opt in to clear stuck frame-limiter keys (`MaxPreRenderedFrames` / `LowLatency_CPL`) in the NVIDIA `Destiny 2` driver profile.
- **BattlEye safe & zero bloat:** Destiny 2 game files, BattlEye anti-cheat, Steam `.vdf` configs, mouse settings (`cvars.xml`), and Desktop shortcuts are never touched.

---

## 🇷🇺 Русская инструкция

![Destiny 2 No-Overlay Launcher RU](./preview_ru.png)

### Запуск за 3 шага
1. Скачай **`Destiny2-FPS-Fix-Kit.bat`** со страницы [Releases](./releases/latest).
2. Запусти файл двойным кликом *(если Windows SmartScreen покажет предупреждение, нажми **«Подробнее» → «Выполнить в любом случае»** — внутри нет `.exe`, весь код открывается прямо здесь на GitHub или в Блокноте)*.
3. Нажми **«Играть в Destiny 2»** и не закрывай свёрнутое окно лаунчера, пока играешь.

### Как работает и безопасность
- **Временно прячет оверлей Steam:** перед запуском переносит 8 скрытых файлов оверлея в папку `overlay_backup` внутри Steam, запускает Steam с ключом `-noverifyfiles` и сразу открывает Destiny 2 (от обычного пользователя, чтобы работали клавиши Discord).
- **Тихий автовозврат после выхода:** следит за игрой и через пару секунд после выхода из Destiny 2 тихо возвращает все файлы обратно — Steam не закрывается и не мигает.
- **Ручной откат:** если компьютер выключился во время игры, просто нажми кнопку **«Вернуть оверлей»** в лаунчере (или один раз запусти обычный ярлык Steam).
- **Опциональный фикс NVIDIA Smooth Motion (RTX 40 / 50):** лаунчер сам определяет видеокарту. На `AMD`, `Intel` и старых `NVIDIA` галочка блокируется автоматически. На RTX 40/50 она по умолчанию выключена и нужна только тем, кто играет с генерацией кадров и ловит просадки FPS.
- **BattlEye safe и ничего лишнего:** файлы Destiny 2, античит BattlEye, конфиги Steam (`.vdf`), мышь (`cvars.xml`) и ярлыки на Рабочем столе не трогаются.

---

**Author / Автор:** `joofik.play` — [Join Discord](https://discord.gg/UC67JCtq7r)
