@echo off
rem Version: v3.1 (2026-12-29)
rem Author: joofik.play (Discord DM)
chcp 65001 >nul
setlocal EnableExtensions
title Destiny 2 FPS Fix Kit v3.1
echo Starting Destiny 2 FPS Fix Kit...
set "BAT_SELF=%~f0"

set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PS_EXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"

set "PS_WS=Hidden"
if "%D2_SELFTEST%"=="1" set "PS_WS=Normal"

"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle %PS_WS% -Command "$m = '###_WPF_GUI_' + 'START_###'; $lines = Get-Content -LiteralPath $env:BAT_SELF -Encoding UTF8; $idx = [Array]::IndexOf($lines, $m); if ($idx -lt 0) { exit 1 }; $tmp = Join-Path $env:TEMP ('D2FpsFixKit_' + $PID + '.ps1'); $body = ($lines[($idx + 1)..($lines.Count - 1)] -join [Environment]::NewLine); [System.IO.File]::WriteAllText($tmp, $body, (New-Object System.Text.UTF8Encoding $true)); try { & $tmp; exit $LASTEXITCODE } finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }"
exit /b %errorlevel%

###_WPF_GUI_START_###
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

try {

$SelfTest    = ($env:D2_SELFTEST -eq '1')
$PreviewPath = $env:D2_PREVIEW
$script:AppVersion = 'v3.1'

# ---------------------------------------------------------------------------
# 1. Localization Dictionary (RU / EN)
# ---------------------------------------------------------------------------
$script:Lang = if ($env:D2_LANG -in @('ru','en')) {
    $env:D2_LANG
} elseif ([System.Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'ru') {
    'ru'
} else {
    'en'
}

$T = @{
    ru = @{
        Title              = 'DESTINY 2'
        Subtitle           = 'Прячет оверлей Steam на время игры и возвращает обратно после выхода'
        AdminPill          = 'Админ'
        BtnElevate         = 'От админа'
        TabHome            = 'ЗАПУСК'
        TabDiag            = 'ДИАГНОСТИКА'
        TabGuide           = 'КАК РАБОТАЕТ'
        TabChangelog       = 'ВЕРСИИ'
        DiagHeroTitle      = 'Диагностика системы'
        DiagHeroSub        = 'Железо, папка Steam, файлы оверлея, права записи и профиль NVIDIA'
        BtnDiagRecheck     = 'Перепроверить всё'
        DiagGpuLbl         = 'Видеокарта'
        DiagDrvLbl         = 'Драйвер'
        DiagCpuLbl         = 'Процессор'
        DiagRamLbl         = 'ОЗУ'
        DiagOsLbl          = 'ОС'
        DiagVramFmt        = '{0} ГБ VRAM'
        DiagCpuSubFmt      = '{0} яд. / {1} пот.'
        DiagRamFmt         = '{0} ГБ'
        DiagRamSpdFmt      = '{0} МГц'
        DiagBuildFmt       = 'Сборка {0}'
        DiagChkSteamTitle  = 'Папка Steam и права записи'
        DiagChkSteamOk     = 'Найдена, запись разрешена ({0})'
        DiagChkSteamNeedAdm = 'Найдена, но нужны права админа ({0})'
        DiagChkSteamMiss   = 'Не найдена — укажи папку с steam.exe'
        BtnDiagChange      = 'Изменить'
        DiagChkOvTitle     = 'Файлы оверлея Steam'
        DiagChkOvOk        = 'На месте {0} из 8 файлов, бэкап пуст'
        DiagChkOvHidden    = 'Скрыто на время игры ({0} в overlay_backup)'
        DiagChkOvLeft      = 'Остались в overlay_backup: {0} ф. (на месте: {1})'
        DiagChkOvNoSteam   = 'Не проверить — сначала укажи папку Steam'
        DiagChkNvTitle     = 'Профиль NVIDIA Smooth Motion'
        DiagChkNvOk        = 'Чисто — застрявший лимит FPS не найден'
        DiagChkNvNoProf    = 'Карта подходит, профиля игры в драйвере ещё нет'
        DiagChkNvBug       = 'Найден баг лимита FPS — включи фикс на вкладке ЗАПУСК'
        DiagChkNvNa        = 'Не требуется для этой видеокарты'
        DiagChkProcTitle   = 'Процессы Steam и Destiny 2'
        DiagChkProcReady   = 'Destiny 2 закрыта · Steam: {0}'
        DiagChkProcOpen    = 'Destiny 2 запущена · Steam: {0}'
        DiagProcRun        = 'запущен'
        DiagProcStop       = 'не запущен'
        DiagPassFmt        = 'Пройдено проверок: {0} из {1}'
        DiagHelpTitle      = 'Нужна помощь?'
        DiagHelpBody       = 'Скопируй диагностику и отправь joofik.play в Discord. Имя пользователя в путях скрывается автоматически.'
        BtnCopyDiag        = 'Копировать диагностику'
        BtnCopyDiagDone    = '✓ Скопировано в буфер'
        BtnOpenSteamDir    = 'Открыть папку Steam'
        LogDiagCopied      = 'Диагностика скопирована в буфер обмена (личные пути скрыты).'
        LogDiagRechecked   = 'Диагностика перепроверена.'
        DiagSubStatus      = 'Состояние'
        DiagSubFg          = 'Генерация кадров'
        FgHeroTitle        = 'Генерация кадров'
        FgHeroSub          = 'В самой Destiny 2 нет DLSS/FSR — проверка безопасных вариантов без вмешательства в BattlEye'
        BtnFgRecheck       = 'Проверить снова'
        BtnChecking        = 'Проверяю...'
        BtnCheckedDone     = '✓ Проверено'
        BtnRefreshedDone   = '✓ Обновлено'
        FgRecPrefix        = 'Подходит для вашей видеокарты: '
        FgRecNv            = 'NVIDIA Smooth Motion (рекомендуемое — меньше задержка ввода)'
        FgRecAmd           = 'AMD AFMF (рекомендуемое) · Lossless Scaling'
        FgRecOther         = 'Lossless Scaling (LSFG)'
        FgSmTitle          = 'NVIDIA Smooth Motion'
        FgSmDescOk         = 'Лучший вариант для RTX 40/50: меньше задержка ввода (input lag), включается в NVIDIA App.'
        FgSmDescOldDrv     = 'Карта RTX 40/50 подходит, но драйвер устарел — обнови драйвер NVIDIA.'
        FgSmDescOldNv      = 'Работает только на RTX 40 и 50 (на RTX 20/30 и ниже недоступно).'
        FgSmDescNonNv      = 'Только для видеокарт NVIDIA RTX 40 и 50.'
        FgAfmfTitle        = 'AMD Fluid Motion Frames (AFMF)'
        FgAfmfDescOk       = 'Драйверная генерация кадров AMD — включается в AMD Software: Adrenalin.'
        FgAfmfDescOldAmd   = 'Поддерживается на Radeon RX 6000 / 7000 / 9000 и новее.'
        FgAfmfDescNonAmd   = 'Только для видеокарт AMD Radeon RX 6000 / 7000 / 9000.'
        FgHagsTitle        = 'Аппаратное планирование GPU (HAGS)'
        FgHagsDescOn       = 'Включено в Windows — обязательное условие для NVIDIA Smooth Motion.'
        FgHagsDescOff      = 'Выключено в Windows — без него NVIDIA Smooth Motion не включится (Параметры → Дисплей → Графика).'
        FgNvAppTitle       = 'NVIDIA App'
        FgNvAppDescOk      = 'Установлено — именно здесь включается Smooth Motion для Destiny 2.'
        FgNvAppDescGfe     = 'Найден старый GeForce Experience — для Smooth Motion нужно обновиться до NVIDIA App.'
        FgNvAppDescMiss    = 'Не найдено — нужно для включения Smooth Motion на RTX 40/50.'
        FgNvAppDescNa      = 'Нужно только для видеокарт NVIDIA RTX 40/50.'
        FgLsTitle          = 'Lossless Scaling (LSFG)'
        FgLsDescInst       = 'Найден на ПК — работает на любой карте, но задержка ввода (input lag) выше, чем у NVIDIA Smooth Motion.'
        FgLsDescAvail      = 'Универсальный вариант в Steam для любой карты, но задержка ввода (input lag) выше, чем у NVIDIA Smooth Motion.'
        FgStSupported      = 'Поддерживается'
        FgStUnsupported    = 'Не поддерживается'
        FgStNotForGpu      = 'Не для этой карты'
        FgStEnabled        = 'Включено'
        FgStDisabled       = 'Выключено'
        FgStInstalled      = 'Установлено'
        FgStInstalledM     = 'Установлен'
        FgStNotInstalled   = 'Не установлено'
        FgStUpdateDrv      = 'Обнови драйвер'
        FgStOldGfe         = 'Старый GFE'
        FgStAvailSteam     = 'Доступно в Steam'
        SafeNote           = 'BattlEye не трогается, код открыт в Блокноте'
        AuthorCredit       = 'joofik.play (Discord DM)'

        HeroReady          = 'Запуск Destiny 2 без фризов и инпут-лага'
        HeroBugNv          = 'Найден баг дропа FPS в профиле NVIDIA'
        HeroMissingSteam   = 'Укажи папку Steam для запуска'
        HeroGameOpen       = 'Сначала закрой Destiny 2'
        HeroWaiting        = 'Жду запуска Destiny 2 без оверлея'
        HeroPlaying        = 'Destiny 2 запущена без оверлея'

        SumHeader          = 'Сводка'
        SumSteamLbl        = 'Оверлей Steam'
        SumGpuLbl          = 'Видеокарта'
        SumNvLbl           = 'Фикс NVIDIA'
        SumAcLbl           = 'Античит BattlEye'
        SumNvOn            = 'Включён'
        SumNvOff           = 'Выключен'
        SumNvNa            = 'Не нужен'
        SumAcVal           = 'Не трогается'

        FooterReady        = 'Всё готово к игре'
        FooterWaiting      = 'Жду запуска Destiny 2...'
        FooterPlaying      = 'Destiny 2 запущена без оверлея'
        FooterNoSteam      = 'Не найдена папка Steam'
        FooterGameOpen     = 'Сначала закрой Destiny 2'

        BannerExternalGame = 'Destiny 2 уже запущена — закрой игру перед запуском отсюда.'
        BannerWaiting      = 'Оверлей спрятан. Жду запуска Destiny 2 — не закрывай окно, после выхода всё вернётся само.'
        BannerPlaying      = 'Destiny 2 запущена без оверлея. Как выйдешь из игры, файлы оверлея тихо вернутся на место.'

        Card1Title         = 'Оверлей Steam'
        Card1Desc          = 'Убирает 8 файлов оверлея в overlay_backup, запускает Steam с -noverifyfiles и Destiny 2, а после выхода возвращает всё назад.'
        Card1PathPrefix    = 'Папка Steam: '
        BtnSteamBrowse     = 'Выбрать...'
        SteamHintOk        = 'Определена автоматически. Если меняешь вручную — выбирай папку самого Steam (где лежит steam.exe), НЕ папку с игрой Destiny 2.'
        SteamHintMissing   = 'Укажи папку самого Steam, где лежит steam.exe (НЕ папку с игрой Destiny 2). Обычно: C:\Program Files (x86)\Steam'
        SteamBrowsePrompt  = 'Выбери папку самого Steam, где лежит steam.exe (НЕ папку игры Destiny 2). Обычно: C:\Program Files (x86)\Steam'
        LogSteamAutoParent = 'Выбрана подпапка/игра — автоматически указана папка Steam: {0}'
        LogSteamWrongDir   = 'В папке «{0}» нет steam.exe — нужна папка самого Steam (обычно C:\Program Files (x86)\Steam), а не папка игры Destiny 2.'
        StSteamMissing     = 'Steam не найден'
        StSteamReady       = 'Готов'
        StSteamHidden      = 'Скрыт (в игре)'
        StSteamLeftover    = 'В бэкапе ({0} ф.)'

        Card2Title         = 'Фикс NVIDIA Smooth Motion'
        OptionalTag        = '(необязательно)'
        ChkNvFixLabel      = 'Сбрасывать баг дропа FPS перед запуском'
        GpuBadgeOk         = 'Подходит: {0}'
        GpuBadgeBug        = 'Найден баг FPS: {0}'
        GpuBadgeOldNv      = 'Не нужен: {0}'
        GpuBadgeNonNv      = 'Не для этой карты: {0}'
        NvDescOk           = 'Карта поддерживает Smooth Motion. Если не пользуешься генерацией кадров, галочку ставить не нужно.'
        NvDescBug          = 'В профиле Destiny 2 застрял лимит кадров NVIDIA. Лучше поставить галочку ниже.'
        NvDescNoProf       = 'Карта подходит, но профиля Destiny 2 в драйвере ещё нет (зайди в игру один раз).'
        NvDescOldNv        = 'Smooth Motion работает только на RTX 40 и 50. На твоей карте это не нужно — сразу запускай игру.'
        NvDescNonNv        = 'Это нужно только для NVIDIA RTX 40/50 с генерацией кадров. Тебе тут ничего включать не нужно.'

        BtnPlayIdle        = '▶  ИГРАТЬ'
        BtnPlayActive      = '●  В ИГРЕ...'
        BtnRestoreOverlay  = 'Вернуть оверлей'
        BtnRefresh         = 'Обновить'
        LogHeader          = 'Журнал'

        Guide1Title        = 'Что происходит после нажатия кнопки'
        Guide1Body         = "- Переносит 8 файлов оверлея Steam во временную папку overlay_backup (настройки Steam, VDF, мышь и cvars.xml не трогаются).`n- Только если у тебя RTX 40/50 и отмечена галочка NVIDIA на вкладке «Запуск»: сбрасывает застрявший лимит кадров в профиле драйвера Destiny 2.`n- Запускает Steam с ключом -noverifyfiles и открывает Destiny 2, не создавая лишних ярлыков на Рабочем столе.`n- Сворачивается на время игры, а после выхода из Destiny 2 тихо возвращает файлы оверлея на место без перезапуска Steam.`n- Папка Steam находится сама. Если указываешь вручную — выбирай папку с файлом steam.exe (обычно C:\Program Files (x86)\Steam), а не папку с игрой Destiny 2."
        Guide2Title        = 'Нужно ли включать галочку NVIDIA'
        Guide2Body         = "- Для AMD, Intel или старых NVIDIA (RTX 20/30 и ниже) — нет, лаунчер сам заблокирует пункт.`n- Для RTX 40/50 без генерации кадров Smooth Motion — тоже оставляй выключенной.`n- Ставь её только если включаешь Smooth Motion в NVIDIA App и ловишь просадки FPS."
        Guide3Title        = 'Про античит и автора'
        Guide3Body         = "- Файлы Destiny 2 и BattlEye не меняются. Весь скрипт открывается в обычном Блокноте.`n- Автор: joofik.play (Discord для связи в ЛС)"

        Ver31Title         = 'v3.1 (2026-12-29) — Текущая версия'
        Ver31Body          = "- Полностью обновлён тёмный чёрно-зелёный дизайн лаунчера, шрифты, сводка системы и нижняя панель запуска.`n- Добавлена вкладка «ДИАГНОСТИКА» с подвкладками «Состояние» (видеокарта с точным VRAM, драйвер, ЦП, ОЗУ, ОС, 4 проверки, копирование отчёта для Discord без личных путей) и «Генерация кадров» (NVIDIA Smooth Motion, AMD AFMF, HAGS, NVIDIA App, Lossless Scaling с пояснением по input lag).`n- Добавлена понятная подсказка по выбору папки Steam (steam.exe, а не папки игры) с автоисправлением, а кнопки проверки получили быстрый отклик без подвисаний."
        Ver3Title          = 'v3.0 (2026-12-17)'
        Ver3Body           = "- Убрано всё лишнее: правки VDF и реестра Steam, настройки мыши в cvars.xml и постоянный ярлык на Рабочем столе.`n- Одна кнопка запуска: прячет оверлей, стартует Steam с -noverifyfiles и игру, а после выхода тихо возвращает файлы назад.`n- Блок NVIDIA сделан необязательным с понятным определением видеокарты, обновлён внешний вид и шрифты."
        VerPrevTitle       = 'v1.0 - v2.4 (2026-12-13) — Предыдущие версии'
        VerPrevBody        = "- Ранние версии меняли конфиги Steam, отключали сглаживание мыши и оставляли отдельный ярлык для запуска Steam."

        MsgGameOpenTitle   = 'Destiny 2 уже запущена'
        MsgGameOpenBody    = "Сейчас уже запущена Destiny 2.`n`nЗакрой игру перед запуском отсюда."
        MsgNeedAdminTitle  = 'Нужны права администратора'
        MsgNeedAdminBody   = "Нет прав на запись в папку Steam:`n{0}`n`nПерезапустить программу от имени администратора?"
        MsgClosePlayTitle  = 'Идёт игра Destiny 2'
        MsgClosePlayBody   = "Destiny 2 ещё открыта.`nЕсли закрыть окно сейчас, автовозврат оверлея после выхода не сработает (сможешь вернуть потом кнопкой «Вернуть оверлей» или обычным запуском Steam).`n`nВсё равно закрыть?"

        LogReady           = 'Готов к запуску.'
        LogRefreshed       = 'Статус обновлён.'
        LogNoSteam         = 'Не найдена папка Steam (укажи через «Выбрать...»).'
        LogStoppingSteam   = 'Закрываю Steam, чтобы убрать файлы оверлея...'
        LogSteamStopFail   = 'Не удалось закрыть Steam. Закрой его вручную и попробуй снова.'
        LogOverlayHidden   = 'Убрано файлов оверлея в overlay_backup: {0}.'
        LogNvCleared       = 'NVIDIA: баг дропа FPS в профиле Destiny 2 очищен.'
        LogNvWarn          = 'NVIDIA: не удалось очистить профиль ({0}) — продолжаю запуск.'
        LogLaunchSteam     = 'Запускаю Steam без проверки файлов (-noverifyfiles)...'
        LogLaunchD2        = 'Запускаю Destiny 2 — жду входа в игру...'
        LogD2Detected      = 'Destiny 2 запущена. Сворачиваюсь и жду выхода из игры...'
        LogWatchTimeout    = 'Игра не появилась за 3 минуты — тихо возвращаю файлы оверлея.'
        LogAutoRestored    = 'Выход из Destiny 2 замечен — вернул оверлей на место ({0} ф.).'
        LogManualRestored  = 'Оверлей возвращён на место ({0} ф.).'
        LogRestorePartial  = 'Часть файлов занята ({0} осталось в overlay_backup) — закрой игру или нажми «Вернуть оверлей» позже.'
    }
    en = @{
        Title              = 'DESTINY 2'
        Subtitle           = 'Hides Steam overlay while you play and puts it back when you exit'
        AdminPill          = 'Admin'
        BtnElevate         = 'Run as Admin'
        TabHome            = 'LAUNCH'
        TabDiag            = 'DIAGNOSTICS'
        TabGuide           = 'HOW IT WORKS'
        TabChangelog       = 'VERSIONS'
        DiagHeroTitle      = 'System Diagnostics'
        DiagHeroSub        = 'Hardware, Steam folder, overlay files, write access, and NVIDIA profile'
        BtnDiagRecheck     = 'Recheck all'
        DiagGpuLbl         = 'Graphics'
        DiagDrvLbl         = 'Driver'
        DiagCpuLbl         = 'CPU'
        DiagRamLbl         = 'RAM'
        DiagOsLbl          = 'OS'
        DiagVramFmt        = '{0} GB VRAM'
        DiagCpuSubFmt      = '{0}C / {1}T'
        DiagRamFmt         = '{0} GB'
        DiagRamSpdFmt      = '{0} MHz'
        DiagBuildFmt       = 'Build {0}'
        DiagChkSteamTitle  = 'Steam folder & write access'
        DiagChkSteamOk     = 'Found, writable ({0})'
        DiagChkSteamNeedAdm = 'Found, but Administrator rights needed ({0})'
        DiagChkSteamMiss   = 'Not found — pick the folder containing steam.exe'
        BtnDiagChange      = 'Change'
        DiagChkOvTitle     = 'Steam overlay files'
        DiagChkOvOk        = '{0} of 8 files in place, backup empty'
        DiagChkOvHidden    = 'Hidden while playing ({0} in overlay_backup)'
        DiagChkOvLeft      = '{0} file(s) left in overlay_backup ({1} in place)'
        DiagChkOvNoSteam   = 'Cannot check — select Steam folder first'
        DiagChkNvTitle     = 'NVIDIA Smooth Motion profile'
        DiagChkNvOk        = 'Clean — no stuck FPS limiter found'
        DiagChkNvNoProf    = 'GPU supported, no Destiny 2 driver profile yet'
        DiagChkNvBug       = 'Stuck FPS limiter detected — enable the fix on LAUNCH'
        DiagChkNvNa        = 'Not required for this GPU'
        DiagChkProcTitle   = 'Steam & Destiny 2 processes'
        DiagChkProcReady   = 'Destiny 2 closed · Steam: {0}'
        DiagChkProcOpen    = 'Destiny 2 running · Steam: {0}'
        DiagProcRun        = 'running'
        DiagProcStop       = 'not running'
        DiagPassFmt        = 'Checks passed: {0} of {1}'
        DiagHelpTitle      = 'Need help?'
        DiagHelpBody       = 'Copy diagnostics and send to joofik.play on Discord. Your Windows username is automatically hidden.'
        BtnCopyDiag        = 'Copy diagnostics'
        BtnCopyDiagDone    = '✓ Copied to clipboard'
        BtnOpenSteamDir    = 'Open Steam folder'
        LogDiagCopied      = 'Diagnostics copied to clipboard (personal paths hidden).'
        LogDiagRechecked   = 'Diagnostics rechecked.'
        DiagSubStatus      = 'Status'
        DiagSubFg          = 'Frame Generation'
        FgHeroTitle        = 'Frame Generation'
        FgHeroSub          = 'Destiny 2 has no built-in DLSS/FSR — safe driver & external options (BattlEye untouched)'
        BtnFgRecheck       = 'Check again'
        BtnChecking        = 'Checking...'
        BtnCheckedDone     = '✓ Checked'
        BtnRefreshedDone   = '✓ Updated'
        FgRecPrefix        = 'Recommended for your GPU: '
        FgRecNv            = 'NVIDIA Smooth Motion (recommended — lower input lag)'
        FgRecAmd           = 'AMD AFMF (recommended) · Lossless Scaling'
        FgRecOther         = 'Lossless Scaling (LSFG)'
        FgSmTitle          = 'NVIDIA Smooth Motion'
        FgSmDescOk         = 'Best choice for RTX 40/50: lower input lag than Lossless Scaling, enabled in NVIDIA App.'
        FgSmDescOldDrv     = 'Your RTX 40/50 supports it, but the driver looks old — update NVIDIA driver.'
        FgSmDescOldNv      = 'Requires NVIDIA RTX 40 or 50 series (not available on RTX 20/30 or older).'
        FgSmDescNonNv      = 'Only for NVIDIA RTX 40 and 50 series GPUs.'
        FgAfmfTitle        = 'AMD Fluid Motion Frames (AFMF)'
        FgAfmfDescOk       = 'AMD driver-level frame generation — enabled in AMD Software: Adrenalin.'
        FgAfmfDescOldAmd   = 'Supported on Radeon RX 6000 / 7000 / 9000 series and newer.'
        FgAfmfDescNonAmd   = 'Only for AMD Radeon RX 6000 / 7000 / 9000 GPUs.'
        FgHagsTitle        = 'Hardware-Accelerated GPU Scheduling (HAGS)'
        FgHagsDescOn       = 'Enabled in Windows — required for NVIDIA Smooth Motion.'
        FgHagsDescOff      = 'Disabled in Windows — required to enable Smooth Motion (Settings → Display → Graphics).'
        FgNvAppTitle       = 'NVIDIA App'
        FgNvAppDescOk      = 'Installed — Smooth Motion for Destiny 2 is configured here.'
        FgNvAppDescGfe     = 'Legacy GeForce Experience found — upgrade to NVIDIA App for Smooth Motion.'
        FgNvAppDescMiss    = 'Not installed — required to toggle Smooth Motion on RTX 40/50.'
        FgNvAppDescNa      = 'Only needed for NVIDIA RTX 40/50 GPUs.'
        FgLsTitle          = 'Lossless Scaling (LSFG)'
        FgLsDescInst       = 'Installed on this PC — works on any GPU, but adds more input lag than NVIDIA Smooth Motion.'
        FgLsDescAvail      = 'Universal Steam option for any GPU, but adds more input lag than NVIDIA Smooth Motion.'
        FgStSupported      = 'Supported'
        FgStUnsupported    = 'Not supported'
        FgStNotForGpu      = 'Not for this GPU'
        FgStEnabled        = 'Enabled'
        FgStDisabled       = 'Disabled'
        FgStInstalled      = 'Installed'
        FgStInstalledM     = 'Installed'
        FgStNotInstalled   = 'Not installed'
        FgStUpdateDrv      = 'Update driver'
        FgStOldGfe         = 'Legacy GFE'
        FgStAvailSteam     = 'Available on Steam'
        SafeNote           = 'BattlEye untouched, open-source batch script'
        AuthorCredit       = 'joofik.play (Discord DM)'

        HeroReady          = 'Launch Destiny 2 with less input lag & stutters'
        HeroBugNv          = 'FPS-drop bug detected in NVIDIA profile'
        HeroMissingSteam   = 'Select your Steam folder to launch'
        HeroGameOpen       = 'Close Destiny 2 before launching'
        HeroWaiting        = 'Waiting for Destiny 2 (no overlay)'
        HeroPlaying        = 'Destiny 2 is running without overlay'

        SumHeader          = 'Summary'
        SumSteamLbl        = 'Steam overlay'
        SumGpuLbl          = 'Graphics card'
        SumNvLbl           = 'NVIDIA fix'
        SumAcLbl           = 'BattlEye anti-cheat'
        SumNvOn            = 'Enabled'
        SumNvOff           = 'Disabled'
        SumNvNa            = 'Not needed'
        SumAcVal           = 'Untouched'

        FooterReady        = 'Ready to play'
        FooterWaiting      = 'Waiting for Destiny 2...'
        FooterPlaying      = 'Destiny 2 running (no overlay)'
        FooterNoSteam      = 'Steam folder not found'
        FooterGameOpen     = 'Close Destiny 2 first'

        BannerExternalGame = 'Destiny 2 is already running — close the game before launching from here.'
        BannerWaiting      = 'Overlay hidden. Waiting for Destiny 2 to start — keep this window open so files restore automatically.'
        BannerPlaying      = 'Destiny 2 is running without overlay. Files will quietly restore when you exit the game.'

        Card1Title         = 'Steam Overlay'
        Card1Desc          = 'Moves 8 overlay files to overlay_backup, launches Steam with -noverifyfiles and Destiny 2, then restores everything on exit.'
        Card1PathPrefix    = 'Steam folder: '
        BtnSteamBrowse     = 'Browse...'
        SteamHintOk        = 'Detected automatically. If changing manually, pick the main Steam folder (with steam.exe), NOT the Destiny 2 game folder.'
        SteamHintMissing   = 'Pick the main Steam folder containing steam.exe (NOT the Destiny 2 game folder). Usually: C:\Program Files (x86)\Steam'
        SteamBrowsePrompt  = 'Select the main Steam folder containing steam.exe (NOT the Destiny 2 game folder). Usually: C:\Program Files (x86)\Steam'
        LogSteamAutoParent = 'Selected a subfolder/game — automatically switched to Steam folder: {0}'
        LogSteamWrongDir   = 'No steam.exe found in "{0}" — select the main Steam folder (usually C:\Program Files (x86)\Steam), not the Destiny 2 game folder.'
        StSteamMissing     = 'Steam not found'
        StSteamReady       = 'Ready'
        StSteamHidden      = 'Hidden (in game)'
        StSteamLeftover    = 'In backup ({0} files)'

        Card2Title         = 'NVIDIA Smooth Motion Fix'
        OptionalTag        = '(optional)'
        ChkNvFixLabel      = 'Reset FPS-drop bug before launch'
        GpuBadgeOk         = 'Supported: {0}'
        GpuBadgeBug        = 'Bug found: {0}'
        GpuBadgeOldNv      = 'Not needed: {0}'
        GpuBadgeNonNv      = 'Not for this GPU: {0}'
        NvDescOk           = 'Your GPU supports Smooth Motion. Leave unchecked unless you use Frame Generation and get FPS drops.'
        NvDescBug          = 'Stuck NVIDIA frame limiter found in the Destiny 2 profile. Recommend checking the box below.'
        NvDescNoProf       = 'Your GPU supports Smooth Motion, but the Destiny 2 driver profile has not been created yet (launch the game once).'
        NvDescOldNv        = 'Smooth Motion only works on RTX 40 and 50. Not needed for your card, just click Play.'
        NvDescNonNv        = 'Only for NVIDIA RTX 40/50 GPUs using Smooth Motion. Nothing to enable here.'

        BtnPlayIdle        = '▶  PLAY'
        BtnPlayActive      = '●  IN GAME...'
        BtnRestoreOverlay  = 'Restore overlay'
        BtnRefresh         = 'Refresh'
        LogHeader          = 'Log'

        Guide1Title        = 'What happens when you click Play'
        Guide1Body         = "- Moves 8 Steam overlay files into overlay_backup (Steam VDF configs, mouse settings, and cvars.xml are untouched).`n- Only if you have an RTX 40/50 and checked the NVIDIA box on the Launch tab: clears the stuck frame-rate limiter in the Destiny 2 driver profile.`n- Starts Steam with -noverifyfiles and launches Destiny 2 without leaving Desktop shortcuts.`n- Minimizes while you play and silently restores the overlay files when Destiny 2 closes without restarting Steam.`n- The Steam folder is detected automatically. If picking manually, choose the folder with steam.exe (usually C:\Program Files (x86)\Steam), not the Destiny 2 game folder."
        Guide2Title        = 'Should you check the NVIDIA box'
        Guide2Body         = "- AMD, Intel, or older NVIDIA (RTX 20/30): no, the launcher locks it automatically.`n- RTX 40/50 without Smooth Motion: leave it unchecked.`n- Check it only if you turn on Smooth Motion in NVIDIA App and see FPS drops."
        Guide3Title        = 'Anti-cheat and author'
        Guide3Body         = "- Destiny 2 files and BattlEye are never modified. Full script is readable in Notepad.`n- Author: joofik.play (Discord DM)"

        Ver31Title         = 'v3.1 (2026-12-29) — Current version'
        Ver31Body          = "- Refreshed dark obsidian-and-green launcher layout, bold typography, system summary card, and sticky bottom Play bar.`n- Added DIAGNOSTICS tab with Status (GPU + real VRAM, driver, CPU, RAM, OS, 4 live checks, anonymized clipboard report for Discord) and Frame Generation (NVIDIA Smooth Motion, AMD AFMF, HAGS, NVIDIA App, Lossless Scaling with input-lag guidance).`n- Added clear Steam folder hint (steam.exe folder, not the game folder) with auto-parent detection and responsive non-freezing recheck buttons."
        Ver3Title          = 'v3.0 (2026-12-17)'
        Ver3Body           = "- Stripped down to essentials: removed Steam VDF/registry tweaks, cvars.xml mouse edits, and Desktop shortcut creation.`n- One Play button hides overlay, starts Steam (-noverifyfiles) + Destiny 2, and quietly restores files on exit.`n- Optional GPU-aware NVIDIA card, refreshed green UI and crisp native typography."
        VerPrevTitle       = 'v1.0 - v2.4 (2026-12-13) — Previous versions'
        VerPrevBody        = "- Earlier releases also tuned Steam configs, disabled mouse smoothing, and created a Desktop shortcut."

        MsgGameOpenTitle   = 'Destiny 2 is running'
        MsgGameOpenBody    = "Destiny 2 is already running.`n`nClose the game before launching from here."
        MsgNeedAdminTitle  = 'Administrator access needed'
        MsgNeedAdminBody   = "Cannot write to Steam folder:`n{0}`n`nRestart as Administrator?"
        MsgClosePlayTitle  = 'Destiny 2 is still running'
        MsgClosePlayBody   = "Destiny 2 is still open.`nIf you close this window now, auto-restore will not run on exit (you can click Restore overlay or start Steam normally later).`n`nClose anyway?"

        LogReady           = 'Ready.'
        LogRefreshed       = 'Refreshed.'
        LogNoSteam         = 'Steam folder not found (use Browse...).'
        LogStoppingSteam   = 'Closing Steam to hide overlay files...'
        LogSteamStopFail   = 'Could not close Steam. Close it manually and retry.'
        LogOverlayHidden   = 'Moved {0} overlay file(s) to overlay_backup.'
        LogNvCleared       = 'NVIDIA: cleared FPS-drop bug in Destiny 2 profile.'
        LogNvWarn          = 'NVIDIA: could not clear profile ({0}) — continuing launch.'
        LogLaunchSteam     = 'Starting Steam (-noverifyfiles)...'
        LogLaunchD2        = 'Launching Destiny 2 — waiting for game...'
        LogD2Detected      = 'Destiny 2 started. Minimizing and waiting for exit...'
        LogWatchTimeout    = 'Game did not start within 3 minutes — restoring overlay files.'
        LogAutoRestored    = 'Destiny 2 exited — restored overlay ({0} files).'
        LogManualRestored  = 'Overlay restored ({0} files).'
        LogRestorePartial  = 'Some files are still busy ({0} in overlay_backup) — close the game or click Restore later.'
    }
}

# ---------------------------------------------------------------------------
# 2. Lazy Native NVAPI Helper (ONLY compiled & called on RTX 40 / 50!)
# ---------------------------------------------------------------------------
$nvapiCs = @"
using System;
using System.Runtime.InteropServices;

public class D2GuiNvDrsV3 {
    [DllImport("nvapi64.dll", EntryPoint="nvapi_QueryInterface", CallingConvention=CallingConvention.Cdecl)]
    static extern IntPtr QueryInterface(uint id);

    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_Init();
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_Unload();
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_CreateSession(out IntPtr hSession);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_DestroySession(IntPtr hSession);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_LoadSettings(IntPtr hSession);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_SaveSettings(IntPtr hSession);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_FindProfileByName(IntPtr hSession, [MarshalAs(UnmanagedType.LPWStr)] string name, out IntPtr hProfile);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_GetSetting(IntPtr hSession, IntPtr hProfile, uint settingId, ref NVDRS_SETTING_V1 setting);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)] delegate int D_DeleteProfileSetting(IntPtr hSession, IntPtr hProfile, uint settingId);

    [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
    public struct NVDRS_SETTING_V1 {
        public uint version;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst=2048)]
        public string settingName;
        public uint settingId;
        public uint settingType;
        public uint settingLocation;
        public uint isCurrentPredefined;
        public uint isPredefinedValid;
        [MarshalAs(UnmanagedType.ByValArray, SizeConst=4100)]
        public byte[] predefinedValue;
        [MarshalAs(UnmanagedType.ByValArray, SizeConst=4100)]
        public byte[] currentValue;
    }

    public class StatusResult {
        public bool Ok;
        public bool NoProfile;
        public string Error;
        public bool HasPre;
        public uint PreVal;
        public bool HasLl;
        public uint LlVal;
        public int SaveRc;
    }

    static T GetFn<T>(uint id) where T : class {
        IntPtr p = QueryInterface(id);
        if (p == IntPtr.Zero) throw new Exception("Missing NVAPI 0x" + id.ToString("X"));
        return Marshal.GetDelegateForFunctionPointer<T>(p);
    }

    static bool ReadDword(D_GetSetting getSet, IntPtr hSess, IntPtr hProf, uint id, out uint val) {
        var s = new NVDRS_SETTING_V1();
        s.predefinedValue = new byte[4100];
        s.currentValue = new byte[4100];
        s.version = (uint)(Marshal.SizeOf(typeof(NVDRS_SETTING_V1)) | (1 << 16));
        int gr = getSet(hSess, hProf, id, ref s);
        val = (gr == 0 && s.settingLocation == 0) ? BitConverter.ToUInt32(s.currentValue, 0) : 0;
        return (gr == 0 && s.settingLocation == 0);
    }

    public static StatusResult InspectOrFix(bool fix) {
        var res = new StatusResult();
        bool inited = false;
        try {
            var init = GetFn<D_Init>(0x0150E828);
            var createSess = GetFn<D_CreateSession>(0x0694D52E);
            var destroySess = GetFn<D_DestroySession>(0xDAD9CFF8);
            var load = GetFn<D_LoadSettings>(0x375DBD6B);
            var save = GetFn<D_SaveSettings>(0xFCBC7E14);
            var findProf = GetFn<D_FindProfileByName>(0x7E4A9A0B);
            var getSet = GetFn<D_GetSetting>(0x73BF8338);
            var delSet = GetFn<D_DeleteProfileSetting>(0xE4A26362);

            if (init() != 0) { res.Error = "NVAPI init failed"; return res; }
            inited = true;
            IntPtr hSess;
            if (createSess(out hSess) != 0) { res.Error = "DRS session failed"; return res; }
            try {
                if (load(hSess) != 0) { res.Error = "DRS LoadSettings failed"; return res; }
                IntPtr hProf;
                if (findProf(hSess, "Destiny 2", out hProf) != 0) { res.NoProfile = true; res.Error = "No profile"; return res; }

                if (fix) {
                    delSet(hSess, hProf, 0x007BA09E); // MaxPreRenderedFrames
                    delSet(hSess, hProf, 0x0005F543); // LowLatency_CPL
                    res.SaveRc = save(hSess);
                    if (res.SaveRc != 0) { res.Error = "Save error (" + res.SaveRc + ")"; return res; }
                }

                res.HasPre = ReadDword(getSet, hSess, hProf, 0x007BA09E, out res.PreVal);
                res.HasLl  = ReadDword(getSet, hSess, hProf, 0x0005F543, out res.LlVal);
                res.Ok = true;
            } finally {
                destroySess(hSess);
            }
        } catch (Exception ex) {
            res.Error = ex.Message;
        } finally {
            if (inited) {
                try {
                    IntPtr pUnload = QueryInterface(0xD22BDD7E);
                    if (pUnload != IntPtr.Zero) Marshal.GetDelegateForFunctionPointer<D_Unload>(pUnload)();
                } catch {}
            }
        }
        return res;
    }
}
"@

function Ensure-NvApiLoaded {
    if (-not ('D2GuiNvDrsV3' -as [type])) {
        Add-Type -TypeDefinition $nvapiCs
    }
}

# ---------------------------------------------------------------------------
# 3. WPF UI Layout (v3.1 — Dark Green Launcher + Diagnostics & FrameGen)
# ---------------------------------------------------------------------------
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Destiny 2"
        Width="820" Height="560"
        WindowStartupLocation="CenterScreen"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" UseLayoutRounding="True" SnapsToDevicePixels="True"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        FontFamily="Segoe UI Variable Text, Segoe UI">

    <Window.Resources>
        <SolidColorBrush x:Key="BgWindow" Color="#0A0B0B"/>
        <SolidColorBrush x:Key="BgHeader" Color="#0E1010"/>
        <SolidColorBrush x:Key="BgCard" Color="#121515"/>
        <SolidColorBrush x:Key="BgCardAlt" Color="#101313"/>
        <SolidColorBrush x:Key="BgInset" Color="#0C0E0E"/>
        <SolidColorBrush x:Key="BgFooter" Color="#111313"/>
        <SolidColorBrush x:Key="BorderSubtle" Color="#202525"/>
        <SolidColorBrush x:Key="BorderStrong" Color="#2C3333"/>
        <SolidColorBrush x:Key="AccentGreen" Color="#22C55E"/>
        <SolidColorBrush x:Key="AccentGreenHover" Color="#34D36E"/>
        <SolidColorBrush x:Key="AccentGreenPress" Color="#1AA84E"/>
        <SolidColorBrush x:Key="AccentDarkText" Color="#090C0A"/>
        <SolidColorBrush x:Key="TextMain" Color="#FFFFFF"/>
        <SolidColorBrush x:Key="TextBody" Color="#C6CDCB"/>
        <SolidColorBrush x:Key="TextMuted" Color="#848C8A"/>

        <Style x:Key="DarkBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#E5EAE8"/>
            <Setter Property="Background" Value="#181C1C"/>
            <Setter Property="BorderBrush" Value="#2A3030"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="13,6"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="6"
                                Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#222828"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#384242"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#131616"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.44"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="GhostBtn" TargetType="Button" BasedOn="{StaticResource DarkBtn}">
            <Setter Property="Background" Value="#181C1C"/>
            <Setter Property="BorderBrush" Value="#2A3030"/>
            <Setter Property="Foreground" Value="#E5EAE8"/>
        </Style>

        <Style x:Key="TabBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#8E9694"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="11,6"/>
            <Setter Property="FontFamily" Value="Segoe UI Variable Display, Segoe UI"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="FontStyle" Value="Italic"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="5"
                                Background="{TemplateBinding Background}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="TabActiveBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#090C0A"/>
            <Setter Property="Background" Value="#22C55E"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="12,6"/>
            <Setter Property="FontFamily" Value="Segoe UI Variable Display, Segoe UI"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="ExtraBold"/>
            <Setter Property="FontStyle" Value="Italic"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="5"
                                Background="{TemplateBinding Background}"
                                Padding="{TemplateBinding Padding}"
                                RenderTransformOrigin="0.5,0.5">
                            <Border.RenderTransform>
                                <SkewTransform AngleX="-10"/>
                            </Border.RenderTransform>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"
                                              RenderTransformOrigin="0.5,0.5">
                                <ContentPresenter.RenderTransform>
                                    <SkewTransform AngleX="10"/>
                                </ContentPresenter.RenderTransform>
                            </ContentPresenter>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#34D36E"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="PrimaryBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#090C0A"/>
            <Setter Property="Background" Value="#22C55E"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="22,0"/>
            <Setter Property="FontFamily" Value="Segoe UI Variable Display, Segoe UI"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="FontWeight" Value="Black"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="6"
                                Background="{TemplateBinding Background}"
                                Padding="{TemplateBinding Padding}"
                                RenderTransformOrigin="0.5,0.5">
                            <Border.RenderTransform>
                                <SkewTransform AngleX="-10"/>
                            </Border.RenderTransform>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"
                                              RenderTransformOrigin="0.5,0.5">
                                <ContentPresenter.RenderTransform>
                                    <SkewTransform AngleX="10"/>
                                </ContentPresenter.RenderTransform>
                            </ContentPresenter>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#34D36E"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#1AA84E"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Bd" Property="Background" Value="#172E20"/>
                                <Setter Property="Foreground" Value="#6D8776"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="LangOnBtn" TargetType="Button">
            <Setter Property="Padding" Value="9,3"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="FontWeight" Value="ExtraBold"/>
            <Setter Property="Background" Value="#22C55E"/>
            <Setter Property="BorderBrush" Value="#22C55E"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Foreground" Value="#090C0A"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="4"
                                Background="{TemplateBinding Background}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="LangOffBtn" TargetType="Button">
            <Setter Property="Padding" Value="9,3"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderBrush" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Foreground" Value="#8E9694"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="4"
                                Background="{TemplateBinding Background}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="VerPillBtn" TargetType="Button">
            <Setter Property="Padding" Value="0"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="Transparent" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Foreground" Value="#4ADE80"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="WinCtrlBtn" TargetType="Button">
            <Setter Property="Width" Value="28"/>
            <Setter Property="Height" Value="26"/>
            <Setter Property="Foreground" Value="#848C8A"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="4" Background="{TemplateBinding Background}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#1D2222"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="StatusPillBorder" TargetType="Border">
            <Setter Property="CornerRadius" Value="5"/>
            <Setter Property="Padding" Value="9,3"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="VerticalAlignment" Value="Center"/>
        </Style>

        <Style x:Key="SubTabBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#8E9694"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderBrush" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0,0,0,2"/>
            <Setter Property="Padding" Value="2,0,2,7"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="SubTabActiveBtn" TargetType="Button" BasedOn="{StaticResource SubTabBtn}">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="BorderBrush" Value="#22C55E"/>
            <Setter Property="FontWeight" Value="Bold"/>
        </Style>

        <Style x:Key="DarkCheck" TargetType="CheckBox">
            <Setter Property="Foreground" Value="#E5EAE8"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Border x:Name="Track" Width="36" Height="20" CornerRadius="10"
                                    Background="#252B2B" BorderBrush="#333B3B" BorderThickness="1"
                                    Margin="0,0,10,0" VerticalAlignment="Center">
                                <Border x:Name="Thumb" Width="14" Height="14" CornerRadius="7"
                                        Background="#FFFFFF" HorizontalAlignment="Left"
                                        VerticalAlignment="Center" Margin="2,0,0,0"/>
                            </Border>
                            <ContentPresenter VerticalAlignment="Center"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Track" Property="Background" Value="#22C55E"/>
                                <Setter TargetName="Track" Property="BorderBrush" Value="#22C55E"/>
                                <Setter TargetName="Thumb" Property="HorizontalAlignment" Value="Right"/>
                                <Setter TargetName="Thumb" Property="Margin" Value="0,0,2,0"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Border x:Name="RootBorder" CornerRadius="10" Background="{StaticResource BgWindow}"
            BorderBrush="#232929" BorderThickness="1" ClipToBounds="True">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>

            <!-- Unified Top Bar (VODKA style) -->
            <Border x:Name="TitleBar" Grid.Row="0" Background="{StaticResource BgHeader}" CornerRadius="9,9,0,0"
                    BorderBrush="#1E2323" BorderThickness="0,0,0,1" Padding="18,11">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                        <Viewbox Width="28" Height="28" VerticalAlignment="Center" Margin="0,0,0,0">
                            <Canvas Width="240" Height="240">
                                <Path Data="M 32 104 C 32 46, 72 14, 120 14 C 168 14, 208 46, 208 104 L 208 196 C 208 218, 192 230, 170 230 L 70 230 C 48 230, 32 218, 32 196 Z"
                                      Fill="#1D2622" Stroke="#2D3B35" StrokeThickness="5"/>
                                <Path Data="M 118 36 C 156 38, 184 68, 184 112 L 184 176 C 184 198, 170 210, 148 210 L 92 210 C 70 210, 56 198, 56 176 L 56 142 C 56 116, 74 104, 92 92 C 110 79, 118 60, 118 36 Z"
                                      Fill="#1DA85A" Stroke="#F7F5F0" StrokeThickness="11" StrokeLineJoin="Round"/>
                                <Ellipse Canvas.Left="83.5" Canvas.Top="129.5" Width="21" Height="21" Fill="#F7F5F0"/>
                                <Ellipse Canvas.Left="137.5" Canvas.Top="129.5" Width="21" Height="21" Fill="#F7F5F0"/>
                                <Path Data="M 131 157 L 131 170 C 131 179, 126 184, 120 184 C 115 184, 111 179, 111 172"
                                      Stroke="#F7F5F0" StrokeThickness="8.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
                            </Canvas>
                        </Viewbox>
                        <TextBlock x:Name="TitleText" Text="DESTINY 2"
                                   FontFamily="Segoe UI Variable Display, Segoe UI"
                                   Foreground="{StaticResource TextMain}"
                                   FontSize="16.5" FontWeight="Black" FontStyle="Italic"
                                   VerticalAlignment="Center" Margin="9,0,14,0"/>
                        <Button x:Name="TabHomeBtn" Style="{StaticResource TabActiveBtn}" Content="ЗАПУСК" Margin="2,0,4,0" VerticalAlignment="Center"/>
                        <Button x:Name="TabDiagBtn" Style="{StaticResource TabBtn}" Content="ДИАГНОСТИКА" Margin="2,0,4,0" VerticalAlignment="Center"/>
                        <Button x:Name="TabGuideBtn" Style="{StaticResource TabBtn}" Content="КАК РАБОТАЕТ" Margin="2,0,4,0" VerticalAlignment="Center"/>
                        <Button x:Name="TabChangelogBtn" Style="{StaticResource TabBtn}" Content="ВЕРСИИ" Margin="2,0,4,0" VerticalAlignment="Center"/>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                        <Border Background="#161A1A" BorderBrush="#252B2B" BorderThickness="1"
                                CornerRadius="6" Padding="2" Margin="0,0,8,0" VerticalAlignment="Center">
                            <StackPanel Orientation="Horizontal">
                                <Button x:Name="BtnLangRu" Style="{StaticResource LangOnBtn}" Content="RU" Margin="0,0,2,0"/>
                                <Button x:Name="BtnLangEn" Style="{StaticResource LangOffBtn}" Content="EN"/>
                            </StackPanel>
                        </Border>
                        <Border x:Name="AdminPill" Background="#11261A" BorderBrush="#22C55E" BorderThickness="1"
                                CornerRadius="6" Padding="9,4" Margin="0,0,8,0" VerticalAlignment="Center" Visibility="Collapsed">
                            <TextBlock x:Name="AdminPillText" Text="Админ" Foreground="#4ADE80" FontSize="11" FontWeight="SemiBold"/>
                        </Border>
                        <Button x:Name="BtnElevateTop" Style="{StaticResource GhostBtn}" Content="От админа"
                                Padding="9,4" FontSize="11" Margin="0,0,8,0" VerticalAlignment="Center" Visibility="Collapsed"/>
                        <Button x:Name="BtnMin" Style="{StaticResource WinCtrlBtn}" Content="−" Margin="0,0,2,0"/>
                        <Button x:Name="BtnClose" Style="{StaticResource WinCtrlBtn}" Content="×"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- Main Content Area -->
            <Grid Grid.Row="1" Margin="20,16,20,14">

                <!-- TAB 1: HOME -->
                <Grid x:Name="PageHome" Visibility="Visible">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <!-- Hero Header -->
                    <StackPanel Grid.Row="0" Margin="0,0,0,14">
                        <TextBlock x:Name="HeroTitleText" Text="Запуск Destiny 2 без фризов и инпут-лага"
                                   FontFamily="Segoe UI Variable Display, Segoe UI"
                                   Foreground="{StaticResource TextMain}"
                                   FontSize="20" FontWeight="ExtraBold"
                                   TextTrimming="CharacterEllipsis"/>
                        <TextBlock x:Name="SubtitleText"
                                   Text="Прячет оверлей Steam на время игры и возвращает обратно после выхода"
                                   Foreground="{StaticResource TextMuted}" FontSize="12"
                                   TextTrimming="CharacterEllipsis" Margin="0,3,0,0"/>
                    </StackPanel>

                    <!-- Session / Warning Banner -->
                    <Border x:Name="SessionBanner" Grid.Row="1" Visibility="Collapsed"
                            Background="#2B2110" BorderBrush="#F59E0B" BorderThickness="1"
                            CornerRadius="8" Padding="13,8" Margin="0,0,0,12">
                        <TextBlock x:Name="SessionBannerText" Foreground="#FDE68A" FontSize="11.5" FontWeight="SemiBold"
                                   TextWrapping="Wrap"/>
                    </Border>

                    <!-- 2-Column Split (VODKA style) -->
                    <Grid Grid.Row="2">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="14"/>
                            <ColumnDefinition Width="275"/>
                        </Grid.ColumnDefinitions>

                        <!-- Left Column: Cards -->
                        <StackPanel Grid.Column="0">
                            <!-- Card 1: Steam Overlay -->
                            <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1"
                                    CornerRadius="10" Padding="16,13" Margin="0,0,0,12">
                                <StackPanel>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,10,0">
                                            <Ellipse Width="7" Height="7" Fill="#22C55E" VerticalAlignment="Center" Margin="0,1,8,0"/>
                                            <TextBlock x:Name="Card1TitleText" Text="Оверлей Steam"
                                                       FontFamily="Segoe UI Variable Display, Segoe UI"
                                                       Foreground="{StaticResource TextMain}"
                                                       FontSize="14.5" FontWeight="Bold" VerticalAlignment="Center"/>
                                        </StackPanel>
                                        <Border x:Name="SteamStatusPill" Grid.Column="1" Style="{StaticResource StatusPillBorder}">
                                            <TextBlock x:Name="SteamStatusText" Text="..." FontSize="11" FontWeight="SemiBold"/>
                                        </Border>
                                    </Grid>
                                    <TextBlock x:Name="Card1DescText" Foreground="#A7B0AE" FontSize="12" TextWrapping="Wrap" Margin="0,7,0,10"/>
                                    <Border Background="#0B0D0D" BorderBrush="#202626" BorderThickness="1"
                                            CornerRadius="7" Padding="10,6">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <TextBlock x:Name="SteamPathText" Grid.Column="0" Foreground="#8E9795" FontSize="11.5"
                                                       TextTrimming="CharacterEllipsis" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                            <Button x:Name="BtnSteamBrowse" Grid.Column="1" Style="{StaticResource GhostBtn}"
                                                    Content="Выбрать..." Padding="10,4" FontSize="11.5"/>
                                        </Grid>
                                    </Border>
                                    <TextBlock x:Name="SteamPathHintText" Foreground="#7E8886" FontSize="11"
                                               TextWrapping="Wrap" Margin="2,8,0,0"/>
                                </StackPanel>
                            </Border>

                            <!-- Card 2: NVIDIA Smooth Motion Bug Fix -->
                            <Border x:Name="NvCard" Background="{StaticResource BgCard}"
                                    BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,13">
                                <StackPanel x:Name="NvCardContent">
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,10,0">
                                            <Ellipse x:Name="NvDot" Width="7" Height="7" Fill="#22C55E" VerticalAlignment="Center" Margin="0,1,8,0"/>
                                            <TextBlock x:Name="Card2TitleText" Text="Фикс NVIDIA Smooth Motion"
                                                       FontFamily="Segoe UI Variable Display, Segoe UI"
                                                       Foreground="{StaticResource TextMain}"
                                                       FontSize="14" FontWeight="Bold" VerticalAlignment="Center"
                                                       TextTrimming="CharacterEllipsis"/>
                                        </StackPanel>
                                        <Border x:Name="GpuCompatPill" Grid.Column="1" Style="{StaticResource StatusPillBorder}" MaxWidth="205">
                                            <TextBlock x:Name="GpuCompatText" Text="..." FontSize="11" FontWeight="SemiBold"
                                                       TextTrimming="CharacterEllipsis"/>
                                        </Border>
                                    </Grid>
                                    <TextBlock x:Name="OptionalTagText" Text="(необязательно)"
                                               Foreground="#7A8280" FontSize="10.5" Margin="15,2,0,0"/>
                                    <TextBlock x:Name="NvDetailText" Foreground="#9AA3A1" FontSize="11.5" TextWrapping="Wrap" Margin="0,6,0,11"/>
                                    <CheckBox x:Name="ChkNvFix" Style="{StaticResource DarkCheck}" IsChecked="False">
                                        <TextBlock x:Name="ChkNvFixText" Foreground="#E5EAE8" FontSize="12.5" TextWrapping="Wrap" MaxWidth="410"/>
                                    </CheckBox>
                                </StackPanel>
                            </Border>
                        </StackPanel>

                        <!-- Right Column: Summary + Activity Log -->
                        <Grid Grid.Column="2">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="12"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>

                            <!-- Summary Card -->
                            <Border Grid.Row="0" Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1"
                                    CornerRadius="10" Padding="15,12">
                                <StackPanel>
                                    <TextBlock x:Name="SumHeaderText" Text="Сводка"
                                               FontFamily="Segoe UI Variable Display, Segoe UI"
                                               Foreground="{StaticResource TextMain}"
                                               FontSize="14" FontWeight="Bold" Margin="0,0,0,9"/>

                                    <Grid Margin="0,0,0,6">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="Auto"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock x:Name="SumSteamLbl" Grid.Column="0" Text="Оверлей Steam" Foreground="#848C8A" FontSize="11.5"/>
                                        <TextBlock x:Name="SumSteamVal" Grid.Column="1" Text="—" Foreground="#4ADE80" FontSize="11.5" FontWeight="SemiBold"
                                                   HorizontalAlignment="Right" Margin="8,0,0,0" TextTrimming="CharacterEllipsis"/>
                                    </Grid>
                                    <Grid Margin="0,0,0,6">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="Auto"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock x:Name="SumGpuLbl" Grid.Column="0" Text="Видеокарта" Foreground="#848C8A" FontSize="11.5"/>
                                        <TextBlock x:Name="SumGpuVal" Grid.Column="1" Text="—" Foreground="#FFFFFF" FontSize="11.5" FontWeight="SemiBold"
                                                   HorizontalAlignment="Right" Margin="8,0,0,0" TextTrimming="CharacterEllipsis"/>
                                    </Grid>
                                    <Grid Margin="0,0,0,6">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="Auto"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock x:Name="SumNvLbl" Grid.Column="0" Text="Фикс NVIDIA" Foreground="#848C8A" FontSize="11.5"/>
                                        <TextBlock x:Name="SumNvVal" Grid.Column="1" Text="—" Foreground="#FFFFFF" FontSize="11.5" FontWeight="SemiBold"
                                                   HorizontalAlignment="Right" Margin="8,0,0,0" TextTrimming="CharacterEllipsis"/>
                                    </Grid>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="Auto"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock x:Name="SumAcLbl" Grid.Column="0" Text="Античит BattlEye" Foreground="#848C8A" FontSize="11.5"/>
                                        <TextBlock x:Name="SumAcVal" Grid.Column="1" Text="Не трогается" Foreground="#4ADE80" FontSize="11.5" FontWeight="SemiBold"
                                                   HorizontalAlignment="Right" Margin="8,0,0,0" TextTrimming="CharacterEllipsis"/>
                                    </Grid>
                                </StackPanel>
                            </Border>

                            <!-- Activity Log Card -->
                            <Border Grid.Row="2" Background="#0D0F0F" BorderBrush="#1E2323" BorderThickness="1"
                                    CornerRadius="10" Padding="12,10">
                                <Grid>
                                    <Grid.RowDefinitions>
                                        <RowDefinition Height="Auto"/>
                                        <RowDefinition Height="*"/>
                                    </Grid.RowDefinitions>
                                    <TextBlock x:Name="LogHeaderText" Grid.Row="0" Text="Журнал" Foreground="#737B79"
                                               FontSize="10.5" FontWeight="Bold" Margin="0,0,0,5"/>
                                    <TextBox x:Name="LogBox" Grid.Row="1" Background="Transparent" Foreground="#9AA3A1"
                                             BorderThickness="0" IsReadOnly="True" VerticalScrollBarVisibility="Auto"
                                             TextWrapping="Wrap" FontFamily="Cascadia Mono, Consolas" FontSize="10.5" Focusable="False"/>
                                </Grid>
                            </Border>
                        </Grid>
                    </Grid>
                </Grid>

                <!-- TAB 2: DIAGNOSTICS -->
                <Grid x:Name="PageDiag" Visibility="Collapsed">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>

                    <!-- Sub-tabs: Status | Frame Generation -->
                    <Border Grid.Row="0" BorderBrush="#1C2121" BorderThickness="0,0,0,1" Margin="0,0,0,11">
                        <StackPanel Orientation="Horizontal">
                            <Button x:Name="SubDiagStatusBtn" Style="{StaticResource SubTabActiveBtn}" Content="Состояние" Margin="0,0,18,0"/>
                            <Button x:Name="SubDiagFgBtn" Style="{StaticResource SubTabBtn}" Content="Генерация кадров"/>
                        </StackPanel>
                    </Border>

                    <!-- Sub-tab Views -->
                    <Grid Grid.Row="1">
                        <!-- SUB-TAB 1: STATUS -->
                        <Grid x:Name="DiagSubStatus" Visibility="Visible">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>

                            <!-- Header + Recheck -->
                            <Grid Grid.Row="0" Margin="0,0,0,9">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <StackPanel Grid.Column="0" VerticalAlignment="Center" Margin="0,0,12,0">
                                    <TextBlock x:Name="DiagHeroTitle" Text="Диагностика системы"
                                               FontFamily="Segoe UI Variable Display, Segoe UI"
                                               Foreground="{StaticResource TextMain}"
                                               FontSize="18.5" FontWeight="ExtraBold"/>
                                    <TextBlock x:Name="DiagHeroSub"
                                               Text="Железо, папка Steam, файлы оверлея, права записи и профиль NVIDIA"
                                               Foreground="{StaticResource TextMuted}" FontSize="11.5"
                                               TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                                </StackPanel>
                                <Button x:Name="BtnDiagRecheck" Grid.Column="1" Style="{StaticResource GhostBtn}"
                                        Content="Перепроверить всё" Height="30" VerticalAlignment="Center"/>
                            </Grid>

                            <!-- Hardware Spec Strip -->
                            <Border Grid.Row="1" Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1"
                                    CornerRadius="10" Padding="14,9" Margin="0,0,0,10">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="1.25*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="1.0*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="1.3*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="0.75*"/>
                                <ColumnDefinition Width="10"/>
                                <ColumnDefinition Width="0.95*"/>
                            </Grid.ColumnDefinitions>

                            <StackPanel Grid.Column="0">
                                <TextBlock x:Name="DiagGpuLbl" Text="Видеокарта" Foreground="#7A8280" FontSize="10.5"/>
                                <TextBlock x:Name="DiagGpuVal" Text="—" Foreground="#FFFFFF" FontSize="12" FontWeight="Bold"
                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                <TextBlock x:Name="DiagVramVal" Text="—" Foreground="#4ADE80" FontSize="11" FontWeight="SemiBold"
                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="2">
                                <TextBlock x:Name="DiagDrvLbl" Text="Драйвер" Foreground="#7A8280" FontSize="10.5"/>
                                <TextBlock x:Name="DiagDrvVal" Text="—" Foreground="#FFFFFF" FontSize="12" FontWeight="Bold"
                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                <TextBlock x:Name="DiagDrvFullVal" Text="—" Foreground="#848C8A" FontSize="10.5"
                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="4">
                                <TextBlock x:Name="DiagCpuLbl" Text="Процессор" Foreground="#7A8280" FontSize="10.5"/>
                                <TextBlock x:Name="DiagCpuVal" Text="—" Foreground="#FFFFFF" FontSize="12" FontWeight="Bold"
                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                <TextBlock x:Name="DiagCpuSubVal" Text="—" Foreground="#848C8A" FontSize="10.5"
                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="6">
                                <TextBlock x:Name="DiagRamLbl" Text="ОЗУ" Foreground="#7A8280" FontSize="10.5"/>
                                <TextBlock x:Name="DiagRamVal" Text="—" Foreground="#FFFFFF" FontSize="12" FontWeight="Bold"
                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                <TextBlock x:Name="DiagRamSubVal" Text="—" Foreground="#848C8A" FontSize="10.5"
                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="8">
                                <TextBlock x:Name="DiagOsLbl" Text="ОС" Foreground="#7A8280" FontSize="10.5"/>
                                <TextBlock x:Name="DiagOsVal" Text="—" Foreground="#FFFFFF" FontSize="12" FontWeight="Bold"
                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                <TextBlock x:Name="DiagOsSubVal" Text="—" Foreground="#848C8A" FontSize="10.5"
                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                            </StackPanel>
                        </Grid>
                    </Border>

                    <!-- Checks + Help Card -->
                    <Grid Grid.Row="2">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="14"/>
                            <ColumnDefinition Width="255"/>
                        </Grid.ColumnDefinitions>

                        <!-- Left: System Checks -->
                        <Border Grid.Column="0" Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1"
                                CornerRadius="10" Padding="14,11">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="*"/>
                                    <RowDefinition Height="Auto"/>
                                </Grid.RowDefinitions>

                                <StackPanel Grid.Row="0">
                                    <!-- Check 1: Steam Folder & Write Access -->
                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,1,0,8" Margin="0,0,0,8">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <Border x:Name="ChkSteamIconBg" Grid.Column="0" Width="24" Height="24" CornerRadius="6"
                                                    Background="#11261A" BorderBrush="#22C55E" BorderThickness="1"
                                                    VerticalAlignment="Center" Margin="0,0,11,0">
                                                <TextBlock x:Name="ChkSteamIcon" Text="✓" Foreground="#4ADE80"
                                                           FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                            </Border>
                                            <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="0,0,10,0">
                                                <TextBlock x:Name="ChkSteamTitle" Text="Папка Steam и права записи"
                                                           Foreground="#FFFFFF" FontSize="12.5" FontWeight="SemiBold"/>
                                                <TextBlock x:Name="ChkSteamDetail" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                                            </StackPanel>
                                            <Button x:Name="BtnDiagSteamChange" Grid.Column="2" Style="{StaticResource GhostBtn}"
                                                    Content="Изменить" Padding="10,4" FontSize="11" VerticalAlignment="Center"/>
                                        </Grid>
                                    </Border>

                                    <!-- Check 2: Overlay Files -->
                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,0,0,8" Margin="0,0,0,8">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="*"/>
                                            </Grid.ColumnDefinitions>
                                            <Border x:Name="ChkOvIconBg" Grid.Column="0" Width="24" Height="24" CornerRadius="6"
                                                    Background="#11261A" BorderBrush="#22C55E" BorderThickness="1"
                                                    VerticalAlignment="Center" Margin="0,0,11,0">
                                                <TextBlock x:Name="ChkOvIcon" Text="✓" Foreground="#4ADE80"
                                                           FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                            </Border>
                                            <StackPanel Grid.Column="1" VerticalAlignment="Center">
                                                <TextBlock x:Name="ChkOvTitle" Text="Файлы оверлея Steam"
                                                           Foreground="#FFFFFF" FontSize="12.5" FontWeight="SemiBold"/>
                                                <TextBlock x:Name="ChkOvDetail" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                                            </StackPanel>
                                        </Grid>
                                    </Border>

                                    <!-- Check 3: NVIDIA Profile -->
                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,0,0,8" Margin="0,0,0,8">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="Auto"/>
                                                <ColumnDefinition Width="*"/>
                                            </Grid.ColumnDefinitions>
                                            <Border x:Name="ChkNvIconBg" Grid.Column="0" Width="24" Height="24" CornerRadius="6"
                                                    Background="#11261A" BorderBrush="#22C55E" BorderThickness="1"
                                                    VerticalAlignment="Center" Margin="0,0,11,0">
                                                <TextBlock x:Name="ChkNvIcon" Text="✓" Foreground="#4ADE80"
                                                           FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                            </Border>
                                            <StackPanel Grid.Column="1" VerticalAlignment="Center">
                                                <TextBlock x:Name="ChkNvTitle" Text="Профиль NVIDIA Smooth Motion"
                                                           Foreground="#FFFFFF" FontSize="12.5" FontWeight="SemiBold"/>
                                                <TextBlock x:Name="ChkNvDetail" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                                            </StackPanel>
                                        </Grid>
                                    </Border>

                                    <!-- Check 4: Running Processes -->
                                    <Grid Margin="0,0,0,4">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="Auto"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <Border x:Name="ChkProcIconBg" Grid.Column="0" Width="24" Height="24" CornerRadius="6"
                                                Background="#11261A" BorderBrush="#22C55E" BorderThickness="1"
                                                VerticalAlignment="Center" Margin="0,0,11,0">
                                            <TextBlock x:Name="ChkProcIcon" Text="✓" Foreground="#4ADE80"
                                                       FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                        </Border>
                                        <StackPanel Grid.Column="1" VerticalAlignment="Center">
                                            <TextBlock x:Name="ChkProcTitle" Text="Процессы Steam и Destiny 2"
                                                       Foreground="#FFFFFF" FontSize="12.5" FontWeight="SemiBold"/>
                                            <TextBlock x:Name="ChkProcDetail" Text="—" Foreground="#8E9694" FontSize="11"
                                                       TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                                        </StackPanel>
                                    </Grid>
                                </StackPanel>

                                <!-- Summary footer row -->
                                <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="2,10,0,2">
                                    <Ellipse x:Name="DiagPassDot" Width="8" Height="8" Fill="#22C55E"
                                             VerticalAlignment="Center" Margin="0,1,8,0"/>
                                    <TextBlock x:Name="DiagPassSummary" Text="Пройдено проверок: 4 из 4"
                                               Foreground="#4ADE80" FontSize="12" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                </StackPanel>
                            </Grid>
                        </Border>

                        <!-- Right: Need Help? Card -->
                        <Border Grid.Column="2" Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1"
                                CornerRadius="10" Padding="15,14" VerticalAlignment="Top">
                            <StackPanel>
                                <TextBlock x:Name="DiagHelpTitle" Text="Нужна помощь?"
                                           FontFamily="Segoe UI Variable Display, Segoe UI"
                                           Foreground="#FFFFFF" FontSize="14.5" FontWeight="Bold"/>
                                <TextBlock x:Name="DiagHelpBody"
                                           Text="Скопируй диагностику и отправь joofik.play в Discord. Имя пользователя в путях скрывается автоматически."
                                           Foreground="#8E9694" FontSize="11.5" TextWrapping="Wrap"
                                           Margin="0,6,0,14" LineHeight="17"/>
                                <Button x:Name="BtnCopyDiag" Style="{StaticResource GhostBtn}"
                                        Content="Копировать диагностику" Height="36" Margin="0,0,0,8"/>
                                <Button x:Name="BtnOpenSteamDir" Style="{StaticResource GhostBtn}"
                                        Content="Открыть папку Steam" Height="36"/>
                            </StackPanel>
                        </Border>
                    </Grid>
                        </Grid>

                        <!-- SUB-TAB 2: FRAME GENERATION -->
                        <Grid x:Name="DiagSubFg" Visibility="Collapsed">
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>

                            <!-- Header + Recheck -->
                            <Grid Grid.Row="0" Margin="0,0,0,8">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <StackPanel Grid.Column="0" VerticalAlignment="Center" Margin="0,0,12,0">
                                    <TextBlock x:Name="FgHeroTitle" Text="Генерация кадров"
                                               FontFamily="Segoe UI Variable Display, Segoe UI"
                                               Foreground="{StaticResource TextMain}"
                                               FontSize="18.5" FontWeight="ExtraBold"/>
                                    <TextBlock x:Name="FgHeroSub"
                                               Text="В самой Destiny 2 нет DLSS/FSR — проверка безопасных вариантов без вмешательства в BattlEye"
                                               Foreground="{StaticResource TextMuted}" FontSize="11.5"
                                               TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                                </StackPanel>
                                <Button x:Name="BtnFgRecheck" Grid.Column="1" Style="{StaticResource GhostBtn}"
                                        Content="Проверить снова" Height="30" VerticalAlignment="Center"/>
                            </Grid>

                            <!-- Recommended line -->
                            <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="2,0,0,8">
                                <TextBlock x:Name="FgRecPrefixText" Text="Подходит для вашей видеокарты: "
                                           Foreground="#C6CDCB" FontSize="12" FontWeight="SemiBold"/>
                                <TextBlock x:Name="FgRecValueText" Text="—"
                                           Foreground="#4ADE80" FontSize="12" FontWeight="Bold"/>
                            </StackPanel>

                            <!-- 5 FrameGen Component Rows -->
                            <Border Grid.Row="2" Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1"
                                    CornerRadius="10" Padding="16,4" VerticalAlignment="Top">
                                <StackPanel>
                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,9">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                                <TextBlock x:Name="FgSmTitle" Text="NVIDIA Smooth Motion"
                                                           Foreground="#FFFFFF" FontSize="13" FontWeight="Bold"/>
                                                <TextBlock x:Name="FgSmDesc" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                            </StackPanel>
                                            <TextBlock x:Name="FgSmStatus" Grid.Column="1" Text="—"
                                                       Foreground="#4ADE80" FontSize="12" FontWeight="SemiBold"
                                                       VerticalAlignment="Center" Margin="14,0,0,0"/>
                                        </Grid>
                                    </Border>

                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,9">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                                <TextBlock x:Name="FgAfmfTitle" Text="AMD Fluid Motion Frames (AFMF)"
                                                           Foreground="#FFFFFF" FontSize="13" FontWeight="Bold"/>
                                                <TextBlock x:Name="FgAfmfDesc" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                            </StackPanel>
                                            <TextBlock x:Name="FgAfmfStatus" Grid.Column="1" Text="—"
                                                       Foreground="#6F7775" FontSize="12" FontWeight="SemiBold"
                                                       VerticalAlignment="Center" Margin="14,0,0,0"/>
                                        </Grid>
                                    </Border>

                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,9">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                                <TextBlock x:Name="FgHagsTitle" Text="Аппаратное планирование GPU (HAGS)"
                                                           Foreground="#FFFFFF" FontSize="13" FontWeight="Bold"/>
                                                <TextBlock x:Name="FgHagsDesc" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                            </StackPanel>
                                            <TextBlock x:Name="FgHagsStatus" Grid.Column="1" Text="—"
                                                       Foreground="#4ADE80" FontSize="12" FontWeight="SemiBold"
                                                       VerticalAlignment="Center" Margin="14,0,0,0"/>
                                        </Grid>
                                    </Border>

                                    <Border BorderBrush="#1C2121" BorderThickness="0,0,0,1" Padding="0,9">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                                <TextBlock x:Name="FgNvAppTitle" Text="NVIDIA App"
                                                           Foreground="#FFFFFF" FontSize="13" FontWeight="Bold"/>
                                                <TextBlock x:Name="FgNvAppDesc" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                            </StackPanel>
                                            <TextBlock x:Name="FgNvAppStatus" Grid.Column="1" Text="—"
                                                       Foreground="#4ADE80" FontSize="12" FontWeight="SemiBold"
                                                       VerticalAlignment="Center" Margin="14,0,0,0"/>
                                        </Grid>
                                    </Border>

                                    <Border Padding="0,9">
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="Auto"/>
                                            </Grid.ColumnDefinitions>
                                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                                <TextBlock x:Name="FgLsTitle" Text="Lossless Scaling (LSFG)"
                                                           Foreground="#FFFFFF" FontSize="13" FontWeight="Bold"/>
                                                <TextBlock x:Name="FgLsDesc" Text="—" Foreground="#8E9694" FontSize="11"
                                                           TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                                            </StackPanel>
                                            <TextBlock x:Name="FgLsStatus" Grid.Column="1" Text="—"
                                                       Foreground="#4ADE80" FontSize="12" FontWeight="SemiBold"
                                                       VerticalAlignment="Center" Margin="14,0,0,0"/>
                                        </Grid>
                                    </Border>
                                </StackPanel>
                            </Border>
                        </Grid>
                    </Grid>
                </Grid>

                <!-- TAB 3: HOW IT WORKS -->
                <ScrollViewer x:Name="PageGuide" Visibility="Collapsed" VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="0,2,4,2">
                        <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,12" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock x:Name="Guide1Title" FontFamily="Segoe UI Variable Display, Segoe UI" Foreground="#4ADE80" FontSize="14.5" FontWeight="Bold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Guide1Body" Foreground="#C6CDCB" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,12" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock x:Name="Guide2Title" FontFamily="Segoe UI Variable Display, Segoe UI" Foreground="#22C55E" FontSize="14.5" FontWeight="Bold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Guide2Body" Foreground="#C6CDCB" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,12">
                            <StackPanel>
                                <TextBlock x:Name="Guide3Title" FontFamily="Segoe UI Variable Display, Segoe UI" Foreground="#F59E0B" FontSize="14.5" FontWeight="Bold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Guide3Body" Foreground="#C6CDCB" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- TAB 3: CHANGELOG -->
                <ScrollViewer x:Name="PageChangelog" Visibility="Collapsed" VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="0,2,4,2">
                        <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,12" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock x:Name="Ver31Title" FontFamily="Segoe UI Variable Display, Segoe UI" Foreground="#4ADE80" FontSize="14.5" FontWeight="Bold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Ver31Body" Foreground="#C6CDCB" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,12" Margin="0,0,0,10">
                            <StackPanel>
                                <TextBlock x:Name="Ver3Title" FontFamily="Segoe UI Variable Display, Segoe UI" Foreground="#B3BBB9" FontSize="14" FontWeight="Bold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Ver3Body" Foreground="#8E9694" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="#212727" BorderThickness="1" CornerRadius="10" Padding="16,12">
                            <StackPanel>
                                <TextBlock x:Name="VerPrevTitle" FontFamily="Segoe UI Variable Display, Segoe UI" Foreground="#848C8A" FontSize="14" FontWeight="Bold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="VerPrevBody" Foreground="#848C8A" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

            </Grid>

            <!-- Sticky VODKA Bottom Action Bar -->
            <Border Grid.Row="2" Background="{StaticResource BgFooter}" CornerRadius="0,0,9,9"
                    BorderBrush="#222727" BorderThickness="0,1,0,0" Padding="20,11">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <!-- Left: Version & Author -->
                    <StackPanel Grid.Column="0" VerticalAlignment="Center" Margin="0,0,22,0">
                        <Button x:Name="BtnVerPill" Style="{StaticResource VerPillBtn}" Content="v3.1"/>
                        <TextBlock x:Name="AuthorCreditText" Text="joofik.play (Discord DM)"
                                   Foreground="#7A8280" FontSize="10.5" Margin="0,1,0,0"/>
                    </StackPanel>

                    <!-- Center: Status & Safety -->
                    <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="0,0,16,0">
                        <TextBlock x:Name="FooterStatusText" Text="Всё готово к игре"
                                   Foreground="#FFFFFF" FontSize="13" FontWeight="Bold"
                                   TextTrimming="CharacterEllipsis"/>
                        <TextBlock x:Name="SafeNoteText" Text="BattlEye не трогается, код открыт в Блокноте"
                                   Foreground="#7A8280" FontSize="11" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                    </StackPanel>

                    <!-- Right: Actions -->
                    <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button x:Name="BtnRestoreOverlay" Style="{StaticResource GhostBtn}"
                                Content="Вернуть оверлей" Height="38" Margin="0,0,8,0"/>
                        <Button x:Name="BtnRefresh" Style="{StaticResource GhostBtn}"
                                Content="Обновить" Height="38" Margin="0,0,12,0"/>
                        <Button x:Name="BtnPlay" Style="{StaticResource PrimaryBtn}"
                                Content="▶  ИГРАТЬ" Height="40" MinWidth="156" Margin="4,0,4,0"/>
                    </StackPanel>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# Branded Joofik Taskbar & Alt+Tab icon (in-memory vector, zero external files)
try {
    [xml]$iconXaml = @"
<Viewbox xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Width="128" Height="128">
    <Canvas Width="240" Height="240">
        <Path Data="M 32 104 C 32 46, 72 14, 120 14 C 168 14, 208 46, 208 104 L 208 196 C 208 218, 192 230, 170 230 L 70 230 C 48 230, 32 218, 32 196 Z" Fill="#19201D"/>
        <Path Data="M 118 36 C 156 38, 184 68, 184 112 L 184 176 C 184 198, 170 210, 148 210 L 92 210 C 70 210, 56 198, 56 176 L 56 142 C 56 116, 74 104, 92 92 C 110 79, 118 60, 118 36 Z" Fill="#1DA85A" Stroke="#F7F5F0" StrokeThickness="11" StrokeLineJoin="Round"/>
        <Ellipse Canvas.Left="83.5" Canvas.Top="129.5" Width="21" Height="21" Fill="#F7F5F0"/>
        <Ellipse Canvas.Left="137.5" Canvas.Top="129.5" Width="21" Height="21" Fill="#F7F5F0"/>
        <Path Data="M 131 157 L 131 170 C 131 179, 126 184, 120 184 C 115 184, 111 179, 111 172" Stroke="#F7F5F0" StrokeThickness="8.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
    </Canvas>
</Viewbox>
"@
    $iconEl = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $iconXaml))
    $iconEl.Measure([System.Windows.Size]::new(128, 128))
    $iconEl.Arrange([System.Windows.Rect]::new(0, 0, 128, 128))
    $iconEl.UpdateLayout()
    $rtbIcon = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(128, 128, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $rtbIcon.Render($iconEl)
    $encIcon = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $encIcon.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtbIcon))
    $msIcon = New-Object System.IO.MemoryStream
    $encIcon.Save($msIcon)
    $msIcon.Position = 0
    $bmpIcon = [System.Windows.Media.Imaging.BitmapFrame]::Create($msIcon, [System.Windows.Media.Imaging.BitmapCreateOptions]::None, [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
    $bmpIcon.Freeze()
    $msIcon.Dispose()
    $window.Icon = $bmpIcon
} catch {}

$controlNames = @(
    'RootBorder','TitleBar','TitleText','BtnVerPill','HeroTitleText','SubtitleText',
    'BtnLangRu','BtnLangEn','AdminPill','AdminPillText','BtnElevateTop','BtnMin','BtnClose',
    'TabHomeBtn','TabDiagBtn','TabGuideBtn','TabChangelogBtn','SafeNoteText','FooterStatusText',
    'PageHome','PageDiag','PageGuide','PageChangelog',
    'DiagHeroTitle','DiagHeroSub','BtnDiagRecheck',
    'DiagGpuLbl','DiagGpuVal','DiagVramVal',
    'DiagDrvLbl','DiagDrvVal','DiagDrvFullVal',
    'DiagCpuLbl','DiagCpuVal','DiagCpuSubVal',
    'DiagRamLbl','DiagRamVal','DiagRamSubVal',
    'DiagOsLbl','DiagOsVal','DiagOsSubVal',
    'ChkSteamIconBg','ChkSteamIcon','ChkSteamTitle','ChkSteamDetail','BtnDiagSteamChange',
    'ChkOvIconBg','ChkOvIcon','ChkOvTitle','ChkOvDetail',
    'ChkNvIconBg','ChkNvIcon','ChkNvTitle','ChkNvDetail',
    'ChkProcIconBg','ChkProcIcon','ChkProcTitle','ChkProcDetail',
    'DiagPassDot','DiagPassSummary',
    'DiagHelpTitle','DiagHelpBody','BtnCopyDiag','BtnOpenSteamDir',
    'SubDiagStatusBtn','SubDiagFgBtn','DiagSubStatus','DiagSubFg',
    'FgHeroTitle','FgHeroSub','BtnFgRecheck','FgRecPrefixText','FgRecValueText',
    'FgSmTitle','FgSmDesc','FgSmStatus',
    'FgAfmfTitle','FgAfmfDesc','FgAfmfStatus',
    'FgHagsTitle','FgHagsDesc','FgHagsStatus',
    'FgNvAppTitle','FgNvAppDesc','FgNvAppStatus',
    'FgLsTitle','FgLsDesc','FgLsStatus',
    'SessionBanner','SessionBannerText',
    'Card1TitleText','SteamStatusPill','SteamStatusText','Card1DescText','SteamPathText','SteamPathHintText','BtnSteamBrowse',
    'NvCard','NvCardContent','NvDot','Card2TitleText','OptionalTagText','GpuCompatPill','GpuCompatText',
    'NvDetailText','ChkNvFix','ChkNvFixText',
    'SumHeaderText','SumSteamLbl','SumSteamVal','SumGpuLbl','SumGpuVal','SumNvLbl','SumNvVal','SumAcLbl','SumAcVal',
    'BtnPlay','BtnRestoreOverlay','BtnRefresh',
    'LogHeaderText','LogBox','AuthorCreditText',
    'Guide1Title','Guide1Body','Guide2Title','Guide2Body','Guide3Title','Guide3Body',
    'Ver31Title','Ver31Body','Ver3Title','Ver3Body','VerPrevTitle','VerPrevBody'
)
$c = @{}
foreach ($n in $controlNames) {
    $c[$n] = $window.FindName($n)
    if ($null -eq $c[$n]) { throw "Control not found: $n" }
}

# ---------------------------------------------------------------------------
# 4. State & Core Helpers
# ---------------------------------------------------------------------------
$overlayFiles = @(
    'GameOverlayRenderer.dll','GameOverlayRenderer64.dll',
    'gameoverlayui.exe','gameoverlayui64.exe',
    'SteamOverlayVulkanLayer.dll','SteamOverlayVulkanLayer.json',
    'SteamOverlayVulkanLayer64.dll','SteamOverlayVulkanLayer64.json'
)
$nvapiDll = Join-Path $env:SystemRoot 'System32\nvapi64.dll'

$script:CurrentTab    = 'home'
$script:WatchPhase    = 'idle'   # 'idle' | 'waiting_start' | 'playing'
$script:WaitTicks     = 0
$script:ExitTicks     = 0
$script:BackupCount   = 0
$script:GpuName       = 'Unknown GPU'
$script:IsNvGpu       = $false
$script:IsRtx4050     = $false
$script:GpuMode       = 'non_nv' # 'rtx4050' | 'old_nv' | 'non_nv'
$script:LastNvBug     = $false
$script:LastNvNoProf  = $false
$script:HwInfo        = $null
$script:HwFullLoaded  = $false
$script:DiagSubTab    = 'status'
$script:LastFgSummary = ''

function Get-SystemHardwareInfo([bool]$Force = $false, [bool]$GpuOnly = $false) {
    if ($script:HwInfo -and -not $Force -and ($GpuOnly -or $script:HwFullLoaded)) {
        return $script:HwInfo
    }

    if ($Force -or ($null -eq $script:HwInfo)) {
        $gpuFull  = 'Unknown GPU'
        $gpuShort = 'Unknown GPU'
        $vramGb   = 0
        $drvFull  = '—'
        $drvShort = '—'

        try {
            $regAdapters = @()
            $classSub = 'SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
            for ($idx = 0; $idx -lt 10; $idx++) {
                $rk = $null
                try {
                    $rk = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$classSub\$($idx.ToString('0000'))", $false)
                    if ($null -eq $rk) { continue }
                    $desc = [string]$rk.GetValue('DriverDesc')
                    if (-not $desc) { continue }
                    $drv  = [string]$rk.GetValue('DriverVersion')
                    $memBytes = [uint64]0
                    $qwRaw = $rk.GetValue('HardwareInformation.qwMemorySize')
                    if ($null -ne $qwRaw) {
                        if ($qwRaw -is [byte[]] -and $qwRaw.Length -ge 8) {
                            $memBytes = [BitConverter]::ToUInt64($qwRaw, 0)
                        } else {
                            try { $memBytes = [uint64]$qwRaw } catch {}
                        }
                    }
                    if ($memBytes -eq 0) {
                        $mRaw = $rk.GetValue('HardwareInformation.MemorySize')
                        if ($null -ne $mRaw) {
                            if ($mRaw -is [byte[]] -and $mRaw.Length -ge 4) {
                                $memBytes = [uint64][BitConverter]::ToUInt32($mRaw, 0)
                            } else {
                                try { $memBytes = [uint64]([int64]$mRaw -band 0xFFFFFFFFL) } catch {}
                            }
                        }
                    }
                    $regAdapters += @{ Desc = $desc; Drv = $drv; MemBytes = $memBytes }
                } catch {} finally {
                    if ($null -ne $rk) { $rk.Dispose() }
                }
            }

            $picked = $regAdapters | Where-Object { $_.Desc -match 'NVIDIA' } | Select-Object -First 1
            if (-not $picked) { $picked = $regAdapters | Where-Object { $_.Desc -notmatch 'Microsoft Basic Display' } | Select-Object -First 1 }
            if (-not $picked -and $regAdapters.Count -gt 0) { $picked = $regAdapters[0] }

            if ($picked) {
                $gpuFull = [string]$picked.Desc
                if ($picked.Drv) { $drvFull = [string]$picked.Drv }
                if ($picked.MemBytes -gt 0) { $vramGb = [math]::Round([double]$picked.MemBytes / 1GB) }
            }

            # Fallback to CIM only if registry returned no adapter
            if ($gpuFull -eq 'Unknown GPU') {
                $gpus = @(Get-CimInstance Win32_VideoController -Property Name,DriverVersion,AdapterRAM -ErrorAction SilentlyContinue)
                $gpu  = $gpus | Where-Object { $_.Name -match 'NVIDIA' } | Select-Object -First 1
                if (-not $gpu -and $gpus.Count -gt 0) { $gpu = $gpus[0] }
                if ($gpu) {
                    $gpuFull = [string]$gpu.Name
                    if ($gpu.DriverVersion) { $drvFull = [string]$gpu.DriverVersion }
                    if ($gpu.AdapterRAM) { $vramGb = [math]::Round([uint64]$gpu.AdapterRAM / 1GB) }
                }
            }

            if ($gpuFull -ne 'Unknown GPU') {
                $gpuShort = ($gpuFull -replace '^NVIDIA\s+GeForce\s+', '').Trim()
                if ($gpuFull -match 'NVIDIA' -and $drvFull -ne '—') {
                    $digits = $drvFull -replace '\D', ''
                    if ($digits.Length -ge 5) {
                        $tail = $digits.Substring($digits.Length - 5, 5)
                        $drvShort = 'NVIDIA ' + $tail.Substring(0, 3) + '.' + $tail.Substring(3, 2)
                    } else {
                        $drvShort = $drvFull
                    }
                } else {
                    $drvShort = $drvFull
                }
            }
        } catch {}

        if ($SelfTest -and $env:D2_TEST_GPU) {
            $gpuFull  = [string]$env:D2_TEST_GPU
            $gpuShort = ($gpuFull -replace '^NVIDIA\s+GeForce\s+', '').Trim()
        }

        $script:HwInfo = @{
            GpuFull    = $gpuFull
            GpuShort   = $gpuShort
            VramGb     = $vramGb
            DrvFull    = $drvFull
            DrvShort   = $drvShort
            CpuName    = '—'
            CpuCores   = 0
            CpuThreads = 0
            RamGb      = 0
            RamSpeed   = 0
            OsName     = 'Windows'
            OsBuild    = '—'
            OsVer      = '—'
        }
        $script:HwFullLoaded = $false
    }

    if ($GpuOnly -and -not $script:HwFullLoaded) {
        return $script:HwInfo
    }

    if (-not $SelfTest) { Pump-UI }

    $cpuName    = '—'
    $cpuCores   = 0
    $cpuThreads = 0
    try {
        $cpu = Get-CimInstance Win32_Processor -Property Name,NumberOfCores,NumberOfLogicalProcessors -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cpu) {
            $cpuName    = (([string]$cpu.Name) -replace '\(R\)|\(TM\)', '' -replace '\s+', ' ').Trim()
            $cpuCores   = [int]$cpu.NumberOfCores
            $cpuThreads = [int]$cpu.NumberOfLogicalProcessors
        }
    } catch {}

    if (-not $SelfTest) { Pump-UI }

    $ramGb    = 0
    $ramSpeed = 0
    try {
        $mems = @(Get-CimInstance Win32_PhysicalMemory -Property Capacity,ConfiguredClockSpeed,Speed -ErrorAction SilentlyContinue)
        if ($mems.Count -gt 0) {
            $sumBytes = ($mems | Measure-Object -Property Capacity -Sum).Sum
            if ($sumBytes) { $ramGb = [math]::Round([double]$sumBytes / 1GB) }
            $spdObj = $mems | Where-Object { $_.ConfiguredClockSpeed -gt 0 } | Select-Object -First 1
            if ($spdObj) { $ramSpeed = [int]$spdObj.ConfiguredClockSpeed }
            if ($ramSpeed -le 0) {
                $spdObj = $mems | Where-Object { $_.Speed -gt 0 } | Select-Object -First 1
                if ($spdObj) { $ramSpeed = [int]$spdObj.Speed }
            }
        }
        if ($ramGb -le 0) {
            $cs = Get-CimInstance Win32_ComputerSystem -Property TotalPhysicalMemory -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($cs -and $cs.TotalPhysicalMemory) {
                $ramGb = [math]::Round([double]$cs.TotalPhysicalMemory / 1GB)
            }
        }
    } catch {}

    if (-not $SelfTest) { Pump-UI }

    $osName  = 'Windows'
    $osBuild = '—'
    $osVer   = '—'
    try {
        $os = Get-CimInstance Win32_OperatingSystem -Property Caption,BuildNumber,Version -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($os) {
            $osName  = (([string]$os.Caption) -replace '^(Майкрософт|Microsoft)\s+', '').Trim()
            $osBuild = [string]$os.BuildNumber
            $osVer   = [string]$os.Version
        }
    } catch {}

    $script:HwInfo.CpuName    = $cpuName
    $script:HwInfo.CpuCores   = $cpuCores
    $script:HwInfo.CpuThreads = $cpuThreads
    $script:HwInfo.RamGb      = $ramGb
    $script:HwInfo.RamSpeed   = $ramSpeed
    $script:HwInfo.OsName     = $osName
    $script:HwInfo.OsBuild    = $osBuild
    $script:HwInfo.OsVer      = $osVer
    $script:HwFullLoaded      = $true
    return $script:HwInfo
}

function Sanitize-DiagText([string]$text) {
    if (-not $text) { return '' }
    $out = $text
    if ($env:USERPROFILE) {
        $out = [regex]::Replace($out, [regex]::Escape($env:USERPROFILE), '%USERPROFILE%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    if ($env:USERNAME -and $env:USERNAME.Length -ge 2) {
        $out = [regex]::Replace($out, [regex]::Escape($env:USERNAME), '<user>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    return $out
}

function Set-DiagCheck($bgBorder, $iconTb, $detailTb, [string]$kind, [string]$detail) {
    $detailTb.Text = $detail
    switch ($kind) {
        'ok'   { $bgBorder.Background = '#11261A'; $bgBorder.BorderBrush = '#22C55E'; $iconTb.Text = '✓'; $iconTb.Foreground = '#4ADE80' }
        'info' { $bgBorder.Background = '#12222B'; $bgBorder.BorderBrush = '#38BDF8'; $iconTb.Text = 'i'; $iconTb.Foreground = '#7DD3FC' }
        'warn' { $bgBorder.Background = '#2B2110'; $bgBorder.BorderBrush = '#F59E0B'; $iconTb.Text = '!'; $iconTb.Foreground = '#FBBF24' }
        default{ $bgBorder.Background = '#181C1C'; $bgBorder.BorderBrush = '#2B3232'; $iconTb.Text = '•'; $iconTb.Foreground = '#8E9694' }
    }
}

function Refresh-Diagnostics([bool]$ForceHw = $false) {
    $hw = Get-SystemHardwareInfo -Force:$ForceHw -GpuOnly:$false

    $c['DiagGpuVal'].Text     = $hw.GpuShort
    $c['DiagVramVal'].Text    = if ($hw.VramGb -gt 0) { (S 'DiagVramFmt') -f $hw.VramGb } else { '—' }
    $c['DiagDrvVal'].Text     = $hw.DrvShort
    $c['DiagDrvFullVal'].Text = $hw.DrvFull
    $c['DiagCpuVal'].Text     = $hw.CpuName
    $c['DiagCpuSubVal'].Text  = if ($hw.CpuCores -gt 0 -or $hw.CpuThreads -gt 0) { (S 'DiagCpuSubFmt') -f $hw.CpuCores, $hw.CpuThreads } else { '—' }
    $c['DiagRamVal'].Text     = if ($hw.RamGb -gt 0) { (S 'DiagRamFmt') -f $hw.RamGb } else { '—' }
    $c['DiagRamSubVal'].Text  = if ($hw.RamSpeed -gt 0) { (S 'DiagRamSpdFmt') -f $hw.RamSpeed } else { '—' }
    $c['DiagOsVal'].Text      = $hw.OsName
    $c['DiagOsSubVal'].Text   = if ($hw.OsBuild -ne '—') { (S 'DiagBuildFmt') -f $hw.OsBuild } else { '—' }

    $passed = 0

    # Check 1: Steam folder & write access
    $hasSteam = Test-Path -LiteralPath (Join-Path $script:SteamDir 'steam.exe')
    if (-not $hasSteam) {
        Set-DiagCheck $c['ChkSteamIconBg'] $c['ChkSteamIcon'] $c['ChkSteamDetail'] 'warn' (S 'DiagChkSteamMiss')
    } elseif (Test-SteamDirWritable) {
        Set-DiagCheck $c['ChkSteamIconBg'] $c['ChkSteamIcon'] $c['ChkSteamDetail'] 'ok' ((S 'DiagChkSteamOk') -f $script:SteamDir)
        $passed++
    } else {
        Set-DiagCheck $c['ChkSteamIconBg'] $c['ChkSteamIcon'] $c['ChkSteamDetail'] 'warn' ((S 'DiagChkSteamNeedAdm') -f $script:SteamDir)
    }

    # Check 2: Overlay files
    $presentCnt = 0
    if ($hasSteam) {
        $presentCnt = @($overlayFiles | Where-Object { Test-Path -LiteralPath (Join-Path $script:SteamDir $_) }).Count
    }
    $bakDir = Join-Path $script:SteamDir 'overlay_backup'
    $bakCnt = if ($hasSteam -and (Test-Path -LiteralPath $bakDir)) { @(Get-ChildItem -LiteralPath $bakDir -File -ErrorAction SilentlyContinue).Count } else { 0 }
    if (-not $hasSteam) {
        Set-DiagCheck $c['ChkOvIconBg'] $c['ChkOvIcon'] $c['ChkOvDetail'] 'muted' (S 'DiagChkOvNoSteam')
    } elseif ($script:WatchPhase -ne 'idle') {
        Set-DiagCheck $c['ChkOvIconBg'] $c['ChkOvIcon'] $c['ChkOvDetail'] 'info' ((S 'DiagChkOvHidden') -f $bakCnt)
        $passed++
    } elseif ($bakCnt -gt 0) {
        Set-DiagCheck $c['ChkOvIconBg'] $c['ChkOvIcon'] $c['ChkOvDetail'] 'warn' ((S 'DiagChkOvLeft') -f $bakCnt, $presentCnt)
    } else {
        Set-DiagCheck $c['ChkOvIconBg'] $c['ChkOvIcon'] $c['ChkOvDetail'] 'ok' ((S 'DiagChkOvOk') -f $presentCnt)
        $passed++
    }

    # Check 3: NVIDIA Smooth Motion profile
    if ($script:GpuMode -eq 'rtx4050') {
        if ($script:LastNvBug) {
            Set-DiagCheck $c['ChkNvIconBg'] $c['ChkNvIcon'] $c['ChkNvDetail'] 'warn' (S 'DiagChkNvBug')
        } elseif ($script:LastNvNoProf) {
            Set-DiagCheck $c['ChkNvIconBg'] $c['ChkNvIcon'] $c['ChkNvDetail'] 'info' (S 'DiagChkNvNoProf')
            $passed++
        } else {
            Set-DiagCheck $c['ChkNvIconBg'] $c['ChkNvIcon'] $c['ChkNvDetail'] 'ok' (S 'DiagChkNvOk')
            $passed++
        }
    } else {
        Set-DiagCheck $c['ChkNvIconBg'] $c['ChkNvIcon'] $c['ChkNvDetail'] 'muted' (S 'DiagChkNvNa')
        $passed++
    }

    # Check 4: Steam & Destiny 2 processes
    $steamUp = [bool](Get-Process -Name 'steam' -ErrorAction SilentlyContinue)
    $d2Up    = [bool](Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue)
    $stWord  = if ($steamUp) { S 'DiagProcRun' } else { S 'DiagProcStop' }
    if ($d2Up) {
        Set-DiagCheck $c['ChkProcIconBg'] $c['ChkProcIcon'] $c['ChkProcDetail'] 'info' ((S 'DiagChkProcOpen') -f $stWord)
        $passed++
    } else {
        Set-DiagCheck $c['ChkProcIconBg'] $c['ChkProcIcon'] $c['ChkProcDetail'] 'ok' ((S 'DiagChkProcReady') -f $stWord)
        $passed++
    }

    $c['DiagPassSummary'].Text = (S 'DiagPassFmt') -f $passed, 4
    if ($passed -eq 4) {
        $c['DiagPassDot'].Fill            = '#22C55E'
        $c['DiagPassSummary'].Foreground  = '#4ADE80'
    } else {
        $c['DiagPassDot'].Fill            = '#F59E0B'
        $c['DiagPassSummary'].Foreground  = '#FBBF24'
    }

    $c['BtnOpenSteamDir'].IsEnabled = (Test-Path -LiteralPath $script:SteamDir)
    Refresh-FrameGenChecks
}

function Get-FrameGenEnvStatus {
    $hw = Get-SystemHardwareInfo $false

    $hagsOn = $false
    try {
        $gd = Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -ErrorAction SilentlyContinue
        if ($gd -and $null -ne $gd.HwSchMode) {
            $hagsOn = ([int]$gd.HwSchMode -eq 2)
        }
    } catch {}

    $hasNvApp = $false
    foreach ($p in @(
        'C:\Program Files\NVIDIA Corporation\NVIDIA App\CEF\NVIDIA App.exe',
        'C:\Program Files\NVIDIA Corporation\NVIDIA App\NVIDIA App.exe'
    )) {
        try { if (Test-Path -LiteralPath $p) { $hasNvApp = $true; break } } catch {}
    }

    $hasGfe = $false
    try {
        $hasGfe = Test-Path -LiteralPath 'C:\Program Files\NVIDIA Corporation\NVIDIA GeForce Experience\NVIDIA GeForce Experience.exe'
    } catch {}

    $hasLS = $false
    foreach ($rp in @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 993090',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 993090'
    )) {
        try { if (Test-Path -LiteralPath $rp) { $hasLS = $true; break } } catch {}
    }
    if (-not $hasLS -and $script:SteamDir) {
        try {
            $lsDirect = Join-Path $script:SteamDir 'steamapps\common\Lossless Scaling\LosslessScaling.exe'
            if (Test-Path -LiteralPath $lsDirect) { $hasLS = $true }
        } catch {}
    }
    if (-not $hasLS -and $script:SteamDir) {
        try {
            $libVdf = Join-Path $script:SteamDir 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $libVdf) {
                $txt = Get-Content -LiteralPath $libVdf -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
                if ($txt) {
                    $libs = [regex]::Matches($txt, '"path"\s+"([^"]+)"') | ForEach-Object { ($_.Groups[1].Value -replace '\\\\', '\').TrimEnd('\') }
                    foreach ($lib in $libs) {
                        $exe = Join-Path $lib 'steamapps\common\Lossless Scaling\LosslessScaling.exe'
                        if (Test-Path -LiteralPath $exe) { $hasLS = $true; break }
                    }
                }
            }
        } catch {}
    }

    $isAmdGpu = ($script:GpuName -match 'AMD|Radeon')
    $hasAfmf  = $isAmdGpu -and ($script:GpuName -match '\bRX\s*[679]\d{3}|Radeon\s+(7[68]0|8[89]0)M')

    $nvDrvNum = 0.0
    if ($script:IsNvGpu -and $hw.DrvFull -and $hw.DrvFull -ne '—') {
        $digits = $hw.DrvFull -replace '\D', ''
        if ($digits.Length -ge 5) {
            $tail = $digits.Substring($digits.Length - 5, 5)
            $numStr = $tail.Substring(0, 3) + '.' + $tail.Substring(3, 2)
            try { $nvDrvNum = [double]::Parse($numStr, [System.Globalization.CultureInfo]::InvariantCulture) } catch { $nvDrvNum = 0.0 }
        }
    }
    $smOldDrv = ($script:IsRtx4050 -and $nvDrvNum -gt 0 -and $nvDrvNum -lt 572.0)

    return @{
        HagsOn   = $hagsOn
        HasNvApp = $hasNvApp
        HasGfe   = $hasGfe
        HasLS    = $hasLS
        IsAmdGpu = $isAmdGpu
        HasAfmf  = $hasAfmf
        SmOldDrv = $smOldDrv
    }
}

function Refresh-FrameGenChecks {
    $fg = Get-FrameGenEnvStatus

    # Recommended line
    if ($script:IsRtx4050) {
        $c['FgRecValueText'].Text = S 'FgRecNv'
    } elseif ($fg.HasAfmf) {
        $c['FgRecValueText'].Text = S 'FgRecAmd'
    } else {
        $c['FgRecValueText'].Text = S 'FgRecOther'
    }

    # 1. NVIDIA Smooth Motion
    if ($script:IsRtx4050 -and $fg.SmOldDrv) {
        $c['FgSmDesc'].Text         = S 'FgSmDescOldDrv'
        $c['FgSmStatus'].Text       = S 'FgStUpdateDrv'
        $c['FgSmStatus'].Foreground = '#FBBF24'
    } elseif ($script:IsRtx4050) {
        $c['FgSmDesc'].Text         = S 'FgSmDescOk'
        $c['FgSmStatus'].Text       = S 'FgStSupported'
        $c['FgSmStatus'].Foreground = '#4ADE80'
    } elseif ($script:IsNvGpu) {
        $c['FgSmDesc'].Text         = S 'FgSmDescOldNv'
        $c['FgSmStatus'].Text       = S 'FgStUnsupported'
        $c['FgSmStatus'].Foreground = '#6F7775'
    } else {
        $c['FgSmDesc'].Text         = S 'FgSmDescNonNv'
        $c['FgSmStatus'].Text       = S 'FgStNotForGpu'
        $c['FgSmStatus'].Foreground = '#6F7775'
    }

    # 2. AMD AFMF
    if ($fg.HasAfmf) {
        $c['FgAfmfDesc'].Text         = S 'FgAfmfDescOk'
        $c['FgAfmfStatus'].Text       = S 'FgStSupported'
        $c['FgAfmfStatus'].Foreground = '#4ADE80'
    } elseif ($fg.IsAmdGpu) {
        $c['FgAfmfDesc'].Text         = S 'FgAfmfDescOldAmd'
        $c['FgAfmfStatus'].Text       = S 'FgStUnsupported'
        $c['FgAfmfStatus'].Foreground = '#6F7775'
    } else {
        $c['FgAfmfDesc'].Text         = S 'FgAfmfDescNonAmd'
        $c['FgAfmfStatus'].Text       = S 'FgStNotForGpu'
        $c['FgAfmfStatus'].Foreground = '#6F7775'
    }

    # 3. HAGS
    if ($fg.HagsOn) {
        $c['FgHagsDesc'].Text         = S 'FgHagsDescOn'
        $c['FgHagsStatus'].Text       = S 'FgStEnabled'
        $c['FgHagsStatus'].Foreground = '#4ADE80'
    } else {
        $c['FgHagsDesc'].Text         = S 'FgHagsDescOff'
        $c['FgHagsStatus'].Text       = S 'FgStDisabled'
        $c['FgHagsStatus'].Foreground = if ($script:IsRtx4050) { '#FBBF24' } else { '#6F7775' }
    }

    # 4. NVIDIA App
    if ($fg.HasNvApp) {
        $c['FgNvAppDesc'].Text         = S 'FgNvAppDescOk'
        $c['FgNvAppStatus'].Text       = S 'FgStInstalled'
        $c['FgNvAppStatus'].Foreground = '#4ADE80'
    } elseif ($fg.HasGfe) {
        $c['FgNvAppDesc'].Text         = S 'FgNvAppDescGfe'
        $c['FgNvAppStatus'].Text       = S 'FgStOldGfe'
        $c['FgNvAppStatus'].Foreground = if ($script:IsRtx4050) { '#FBBF24' } else { '#6F7775' }
    } elseif ($script:IsRtx4050) {
        $c['FgNvAppDesc'].Text         = S 'FgNvAppDescMiss'
        $c['FgNvAppStatus'].Text       = S 'FgStNotInstalled'
        $c['FgNvAppStatus'].Foreground = '#FBBF24'
    } else {
        $c['FgNvAppDesc'].Text         = S 'FgNvAppDescNa'
        $c['FgNvAppStatus'].Text       = S 'FgStNotForGpu'
        $c['FgNvAppStatus'].Foreground = '#6F7775'
    }

    # 5. Lossless Scaling
    if ($fg.HasLS) {
        $c['FgLsDesc'].Text         = S 'FgLsDescInst'
        $c['FgLsStatus'].Text       = S 'FgStInstalledM'
        $c['FgLsStatus'].Foreground = '#4ADE80'
    } else {
        $c['FgLsDesc'].Text         = S 'FgLsDescAvail'
        $c['FgLsStatus'].Text       = S 'FgStAvailSteam'
        $c['FgLsStatus'].Foreground = '#8E9694'
    }

    $script:LastFgSummary = "SM=$($script:IsRtx4050) | AFMF=$($fg.HasAfmf) | HAGS=$($fg.HagsOn) | NvApp=$($fg.HasNvApp) | LosslessScaling=$($fg.HasLS)"
}

function Build-DiagReportText {
    $hw = Get-SystemHardwareInfo -Force:$false -GpuOnly:$false
    $hasSteam = Test-Path -LiteralPath (Join-Path $script:SteamDir 'steam.exe')
    $writable = if ($hasSteam) { Test-SteamDirWritable } else { $false }
    $presentCnt = if ($hasSteam) { @($overlayFiles | Where-Object { Test-Path -LiteralPath (Join-Path $script:SteamDir $_) }).Count } else { 0 }
    $bakDir = Join-Path $script:SteamDir 'overlay_backup'
    $bakCnt = if ($hasSteam -and (Test-Path -LiteralPath $bakDir)) { @(Get-ChildItem -LiteralPath $bakDir -File -ErrorAction SilentlyContinue).Count } else { 0 }
    $steamUp = [bool](Get-Process -Name 'steam' -ErrorAction SilentlyContinue)
    $d2Up    = [bool](Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue)
    $nvState = if ($script:GpuMode -ne 'rtx4050') { 'not_needed' } elseif ($script:LastNvBug) { 'bug_found' } elseif ($script:LastNvNoProf) { 'no_profile' } else { 'clean' }

    $lines = @(
        "=== Destiny 2 FPS Fix Kit $($script:AppVersion) Diagnostics ==="
        "Time: $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))"
        "Admin: $(Test-IsAdmin) | Lang: $($script:Lang) | Phase: $($script:WatchPhase)"
        "GPU: $($hw.GpuFull) ($($hw.VramGb) GB VRAM)"
        "Driver: $($hw.DrvShort) [$($hw.DrvFull)]"
        "CPU: $($hw.CpuName) ($($hw.CpuCores)C / $($hw.CpuThreads)T)"
        "RAM: $($hw.RamGb) GB @ $($hw.RamSpeed) MHz"
        "OS: $($hw.OsName) ($($hw.OsVer), Build $($hw.OsBuild))"
        "Steam: $(Sanitize-DiagText $script:SteamDir) | Exists: $hasSteam | Writable: $writable"
        "Overlay: $presentCnt/8 in Steam | Backup: $bakCnt file(s)"
        "NVIDIA: mode=$($script:GpuMode) | profile=$nvState | fixChecked=$([bool]$c['ChkNvFix'].IsChecked)"
        "FrameGen: $($script:LastFgSummary)"
        "Processes: steam=$steamUp | destiny2=$d2Up"
        "--- Recent Log ---"
    )
    if ($c['LogBox'].Text) {
        $logLines = @($c['LogBox'].Text -split "`r?`n")
        $tailStart = [Math]::Max(0, $logLines.Count - 6)
        foreach ($l in $logLines[$tailStart..($logLines.Count - 1)]) {
            $lines += (Sanitize-DiagText $l)
        }
    }
    return ($lines -join "`r`n")
}

function S([string]$key) { return $T[$script:Lang][$key] }

function Get-InitialSteamDir {
    foreach ($regPath in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        try {
            $props = Get-ItemProperty $regPath -ErrorAction SilentlyContinue
            foreach ($k in @('SteamPath','InstallPath')) {
                $val = $props.$k
                if ($val) {
                    $dir = ($val -replace '/', '\').TrimEnd('\')
                    if (Test-Path -LiteralPath (Join-Path $dir 'steam.exe')) { return $dir }
                }
            }
        } catch {}
    }
    return 'C:\Program Files (x86)\Steam'
}
$script:SteamDir = Get-InitialSteamDir

function Test-IsAdmin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Add-Log([string]$msg) {
    $ts = (Get-Date).ToString('HH:mm:ss')
    $line = "[$ts] $msg"
    if ($c['LogBox'].Text.Length -gt 0) { $c['LogBox'].AppendText("`r`n$line") }
    else { $c['LogBox'].Text = $line }
    $c['LogBox'].ScrollToEnd()
}

function Set-Pill($border, $textBlock, [string]$text, [string]$kind) {
    $textBlock.Text = $text
    switch ($kind) {
        'ok'   { $border.Background = '#11261A'; $border.BorderBrush = '#22C55E'; $textBlock.Foreground = '#4ADE80' }
        'info' { $border.Background = '#12222B'; $border.BorderBrush = '#38BDF8'; $textBlock.Foreground = '#7DD3FC' }
        'warn' { $border.Background = '#2B2110'; $border.BorderBrush = '#F59E0B'; $textBlock.Foreground = '#FBBF24' }
        default{ $border.Background = '#181C1C'; $border.BorderBrush = '#2B3232'; $textBlock.Foreground = '#8E9694' }
    }
}

function Pump-UI {
    $frame = New-Object System.Windows.Threading.DispatcherFrame
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.BeginInvoke(
        [System.Windows.Threading.DispatcherPriority]::Background,
        [Action[object]]{ param($f) $f.Continue = $false }, $frame
    ) | Out-Null
    [System.Windows.Threading.Dispatcher]::PushFrame($frame)
}

function Detect-GpuSupport([bool]$Force = $false) {
    $hasNvApi = Test-Path -LiteralPath $nvapiDll
    if ($SelfTest -and $env:D2_TEST_GPU) {
        $script:GpuName = $env:D2_TEST_GPU
        $script:IsNvGpu = ($script:GpuName -match 'NVIDIA')
    } else {
        $hw = Get-SystemHardwareInfo -Force:$Force -GpuOnly:(-not $Force)
        $script:GpuName = [string]$hw.GpuFull
        $script:IsNvGpu = $hasNvApi -and ($script:GpuName -match 'NVIDIA')
    }
    $script:IsRtx4050 = $script:IsNvGpu -and ($script:GpuName -match '\bRTX\s*(40|50)\d{2}[A-Za-z]*\b')
    $script:GpuMode   = if ($script:IsRtx4050) { 'rtx4050' } elseif ($script:IsNvGpu) { 'old_nv' } else { 'non_nv' }
}

function Hide-SteamOverlayFiles([string]$steamDir) {
    $bakDir = Join-Path $steamDir 'overlay_backup'
    if (-not (Test-Path -LiteralPath $bakDir)) {
        New-Item -ItemType Directory -Path $bakDir -Force | Out-Null
    }
    $moved = 0
    foreach ($f in $overlayFiles) {
        $src = Join-Path $steamDir $f
        if (Test-Path -LiteralPath $src) {
            Move-Item -LiteralPath $src -Destination (Join-Path $bakDir $f) -Force -ErrorAction Stop
            $moved++
        }
    }
    return $moved
}

function Restore-SteamOverlayFilesSilent([string]$steamDir) {
    $bakDir = Join-Path $steamDir 'overlay_backup'
    if (-not (Test-Path -LiteralPath $bakDir)) {
        return @{ Restored = 0; Remaining = 0 }
    }
    $restored = 0
    for ($attempt = 0; $attempt -lt 5; $attempt++) {
        $files = @(Get-ChildItem -LiteralPath $bakDir -File -ErrorAction SilentlyContinue)
        if ($files.Count -eq 0) { break }
        foreach ($item in $files) {
            $dst = Join-Path $steamDir $item.Name
            try {
                Move-Item -LiteralPath $item.FullName -Destination $dst -Force -ErrorAction Stop
                $restored++
            } catch {}
        }
        $left = @(Get-ChildItem -LiteralPath $bakDir -File -ErrorAction SilentlyContinue)
        if ($left.Count -eq 0) { break }
        Start-Sleep -Milliseconds 800
    }
    $remaining = @(Get-ChildItem -LiteralPath $bakDir -File -ErrorAction SilentlyContinue).Count
    if ($remaining -eq 0) {
        Remove-Item -LiteralPath $bakDir -Force -ErrorAction SilentlyContinue
    }
    return @{ Restored = $restored; Remaining = $remaining }
}

function Get-SteamProcState {
    $procs = @(Get-CimInstance Win32_Process -Filter "Name='steam.exe'" -ErrorAction SilentlyContinue)
    if ($procs.Count -eq 0) {
        return @{ Running = $false; HasNoVerify = $false }
    }
    $hasArg = $false
    foreach ($p in $procs) {
        if ([string]$p.CommandLine -match '(^|\s)-noverifyfiles(\s|$)') { $hasArg = $true; break }
    }
    return @{ Running = $true; HasNoVerify = $hasArg }
}

function Stop-SteamGracefully {
    $targets = @('steam','steamwebhelper','gameoverlayui','gameoverlayui64')
    if (-not (Get-Process -Name $targets -ErrorAction SilentlyContinue)) { return $true }
    Add-Log (S 'LogStoppingSteam')
    $exe = Join-Path $script:SteamDir 'steam.exe'
    if (Test-Path -LiteralPath $exe) {
        Start-Process -FilePath $exe -ArgumentList '-shutdown'
    }
    for ($i = 0; $i -lt 15; $i++) {
        Start-Sleep -Milliseconds 800
        Pump-UI
        if (-not (Get-Process -Name $targets -ErrorAction SilentlyContinue)) { break }
    }
    $left = Get-Process -Name $targets -ErrorAction SilentlyContinue
    if ($left) {
        $left | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
    }
    if (Get-Process -Name $targets -ErrorAction SilentlyContinue) {
        Add-Log (S 'LogSteamStopFail')
        return $false
    }
    return $true
}

function Test-SteamDirWritable {
    $probe = Join-Path $script:SteamDir ('.d2_write_test_' + $PID)
    try {
        [System.IO.File]::WriteAllText($probe, 'ok')
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
        return $true
    } catch {
        return $false
    }
}

function Launch-SteamNoOverlayNonElevated {
    $exe = Join-Path $script:SteamDir 'steam.exe'
    if (-not (Test-Path -LiteralPath $exe)) { return $false }

    if (Test-IsAdmin) {
        $tmpLnk = Join-Path $env:TEMP ("D2SteamNoOverlay_$PID.lnk")
        try {
            $wsh = New-Object -ComObject WScript.Shell
            $sc  = $wsh.CreateShortcut($tmpLnk)
            $sc.TargetPath       = $exe
            $sc.Arguments        = '-noverifyfiles'
            $sc.WorkingDirectory = $script:SteamDir
            $sc.Save()
            Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$tmpLnk`""
            for ($i = 0; $i -lt 25; $i++) {
                Start-Sleep -Milliseconds 800
                Pump-UI
                if (Get-Process -Name 'steam' -ErrorAction SilentlyContinue) { break }
            }
            Start-Sleep -Seconds 3
            Pump-UI
        } finally {
            Remove-Item -LiteralPath $tmpLnk -Force -ErrorAction SilentlyContinue
        }
    } else {
        Start-Process -FilePath $exe -ArgumentList '-noverifyfiles' -WorkingDirectory $script:SteamDir
        for ($i = 0; $i -lt 25; $i++) {
            Start-Sleep -Milliseconds 800
            Pump-UI
            if (Get-Process -Name 'steam' -ErrorAction SilentlyContinue) { break }
        }
        Start-Sleep -Seconds 3
        Pump-UI
    }
    return $true
}

function Launch-Destiny2NonElevated {
    if (Test-IsAdmin) {
        Start-Process -FilePath 'explorer.exe' -ArgumentList 'steam://rungameid/1085660'
    } else {
        Start-Process -FilePath 'steam://rungameid/1085660'
    }
}

# ---------------------------------------------------------------------------
# 5. UI Refresh, Language & Tabs
# ---------------------------------------------------------------------------
function Update-TabStyles {
    $c['PageHome'].Visibility      = if ($script:CurrentTab -eq 'home') { 'Visible' } else { 'Collapsed' }
    $c['PageDiag'].Visibility      = if ($script:CurrentTab -eq 'diag') { 'Visible' } else { 'Collapsed' }
    $c['PageGuide'].Visibility     = if ($script:CurrentTab -eq 'guide') { 'Visible' } else { 'Collapsed' }
    $c['PageChangelog'].Visibility = if ($script:CurrentTab -eq 'changelog') { 'Visible' } else { 'Collapsed' }

    $c['TabHomeBtn'].Style      = $window.FindResource($(if ($script:CurrentTab -eq 'home') { 'TabActiveBtn' } else { 'TabBtn' }))
    $c['TabDiagBtn'].Style      = $window.FindResource($(if ($script:CurrentTab -eq 'diag') { 'TabActiveBtn' } else { 'TabBtn' }))
    $c['TabGuideBtn'].Style     = $window.FindResource($(if ($script:CurrentTab -eq 'guide') { 'TabActiveBtn' } else { 'TabBtn' }))
    $c['TabChangelogBtn'].Style = $window.FindResource($(if ($script:CurrentTab -eq 'changelog') { 'TabActiveBtn' } else { 'TabBtn' }))

    $c['DiagSubStatus'].Visibility  = if ($script:DiagSubTab -eq 'status') { 'Visible' } else { 'Collapsed' }
    $c['DiagSubFg'].Visibility      = if ($script:DiagSubTab -eq 'fg') { 'Visible' } else { 'Collapsed' }
    $c['SubDiagStatusBtn'].Style    = $window.FindResource($(if ($script:DiagSubTab -eq 'status') { 'SubTabActiveBtn' } else { 'SubTabBtn' }))
    $c['SubDiagFgBtn'].Style        = $window.FindResource($(if ($script:DiagSubTab -eq 'fg') { 'SubTabActiveBtn' } else { 'SubTabBtn' }))
}

function Refresh-AllStatus([bool]$ForceHw = $false) {
    $isAdmin = Test-IsAdmin
    $c['AdminPill'].Visibility     = if ($isAdmin) { 'Visible' } else { 'Collapsed' }
    $c['BtnElevateTop'].Visibility = if ($isAdmin) { 'Collapsed' } else { 'Visible' }

    $d2Running = [bool](Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue)

    # Banner
    if ($script:WatchPhase -eq 'waiting_start') {
        $c['SessionBanner'].Visibility  = 'Visible'
        $c['SessionBanner'].Background  = '#12222B'
        $c['SessionBanner'].BorderBrush = '#38BDF8'
        $c['SessionBannerText'].Foreground = '#BAE6FD'
        $c['SessionBannerText'].Text    = S 'BannerWaiting'
    } elseif ($script:WatchPhase -eq 'playing') {
        $c['SessionBanner'].Visibility  = 'Visible'
        $c['SessionBanner'].Background  = '#11261A'
        $c['SessionBanner'].BorderBrush = '#22C55E'
        $c['SessionBannerText'].Foreground = '#86EFAC'
        $c['SessionBannerText'].Text    = S 'BannerPlaying'
    } elseif ($d2Running) {
        $c['SessionBanner'].Visibility  = 'Visible'
        $c['SessionBanner'].Background  = '#2B2110'
        $c['SessionBanner'].BorderBrush = '#F59E0B'
        $c['SessionBannerText'].Foreground = '#FDE68A'
        $c['SessionBannerText'].Text    = S 'BannerExternalGame'
    } else {
        $c['SessionBanner'].Visibility = 'Collapsed'
    }

    # Card 1: Steam Overlay
    $hasSteam = Test-Path -LiteralPath (Join-Path $script:SteamDir 'steam.exe')
    $c['SteamPathText'].Text = (S 'Card1PathPrefix') + $script:SteamDir
    $bakDir = Join-Path $script:SteamDir 'overlay_backup'
    $script:BackupCount = if (Test-Path -LiteralPath $bakDir) { @(Get-ChildItem -LiteralPath $bakDir -File -ErrorAction SilentlyContinue).Count } else { 0 }

    if (-not $hasSteam) {
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] (S 'StSteamMissing') 'warn'
        $c['SumSteamVal'].Text       = S 'StSteamMissing'
        $c['SumSteamVal'].Foreground = '#FBBF24'
        $c['SteamPathHintText'].Text       = S 'SteamHintMissing'
        $c['SteamPathHintText'].Foreground = '#FBBF24'
    } elseif ($script:WatchPhase -ne 'idle') {
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] (S 'StSteamHidden') 'info'
        $c['SumSteamVal'].Text       = S 'StSteamHidden'
        $c['SumSteamVal'].Foreground = '#7DD3FC'
        $c['SteamPathHintText'].Text       = S 'SteamHintOk'
        $c['SteamPathHintText'].Foreground = '#7E8886'
    } elseif ($script:BackupCount -gt 0) {
        $leftTxt = (S 'StSteamLeftover') -f $script:BackupCount
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] $leftTxt 'warn'
        $c['SumSteamVal'].Text       = $leftTxt
        $c['SumSteamVal'].Foreground = '#FBBF24'
        $c['SteamPathHintText'].Text       = S 'SteamHintOk'
        $c['SteamPathHintText'].Foreground = '#7E8886'
    } else {
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] (S 'StSteamReady') 'ok'
        $c['SumSteamVal'].Text       = S 'StSteamReady'
        $c['SumSteamVal'].Foreground = '#4ADE80'
        $c['SteamPathHintText'].Text       = S 'SteamHintOk'
        $c['SteamPathHintText'].Foreground = '#7E8886'
    }

    # Card 2: GPU-Aware Optional NVIDIA Fix
    Detect-GpuSupport $ForceHw
    $c['NvCardContent'].Opacity = 1.0
    $c['SumGpuVal'].Text = $script:GpuName
    $nvBug = $false
    $noProf = $false
    if ($script:GpuMode -eq 'rtx4050') {
        $c['Card2TitleText'].Foreground = '#FFFFFF'
        $c['NvDetailText'].Foreground   = '#9AA3A1'
        $c['ChkNvFix'].IsEnabled        = ($script:WatchPhase -eq 'idle')
        if (-not ($SelfTest -and $env:D2_TEST_GPU)) {
            if (Test-Path -LiteralPath $nvapiDll) {
                Ensure-NvApiLoaded
                $nv = [D2GuiNvDrsV3]::InspectOrFix($false)
                if ($nv.NoProfile) {
                    $noProf = $true
                } elseif ($nv.Ok) {
                    $nvBug = ($nv.HasPre -and $nv.PreVal -ne 0) -or ($nv.HasLl -and $nv.LlVal -ne 0)
                }
            }
        }
        if ($nvBug) {
            $c['NvCard'].BorderBrush = '#F59E0B'
            $c['NvDot'].Fill         = '#F59E0B'
            Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeBug') -f $script:GpuName) 'warn'
            $c['NvDetailText'].Text = S 'NvDescBug'
        } elseif ($noProf) {
            $c['NvCard'].BorderBrush = '#212727'
            $c['NvDot'].Fill         = '#22C55E'
            Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeOk') -f $script:GpuName) 'ok'
            $c['NvDetailText'].Text = S 'NvDescNoProf'
        } else {
            $c['NvCard'].BorderBrush = '#212727'
            $c['NvDot'].Fill         = '#22C55E'
            Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeOk') -f $script:GpuName) 'ok'
            $c['NvDetailText'].Text = S 'NvDescOk'
        }
        if ($c['ChkNvFix'].IsChecked) {
            $c['SumNvVal'].Text       = S 'SumNvOn'
            $c['SumNvVal'].Foreground = '#4ADE80'
        } else {
            $c['SumNvVal'].Text       = S 'SumNvOff'
            $c['SumNvVal'].Foreground = '#C6CDCB'
        }
    } elseif ($script:GpuMode -eq 'old_nv') {
        $c['NvCard'].BorderBrush        = '#212727'
        $c['NvDot'].Fill                = '#4A5250'
        $c['Card2TitleText'].Foreground = '#8A9290'
        $c['NvDetailText'].Foreground   = '#767E7C'
        $c['ChkNvFix'].IsChecked        = $false
        $c['ChkNvFix'].IsEnabled        = $false
        Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeOldNv') -f $script:GpuName) 'muted'
        $c['NvDetailText'].Text         = S 'NvDescOldNv'
        $c['SumNvVal'].Text             = S 'SumNvNa'
        $c['SumNvVal'].Foreground       = '#848C8A'
    } else {
        $c['NvCard'].BorderBrush        = '#212727'
        $c['NvDot'].Fill                = '#4A5250'
        $c['Card2TitleText'].Foreground = '#8A9290'
        $c['NvDetailText'].Foreground   = '#767E7C'
        $c['ChkNvFix'].IsChecked        = $false
        $c['ChkNvFix'].IsEnabled        = $false
        Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeNonNv') -f $script:GpuName) 'muted'
        $c['NvDetailText'].Text         = S 'NvDescNonNv'
        $c['SumNvVal'].Text             = S 'SumNvNa'
        $c['SumNvVal'].Foreground       = '#848C8A'
    }

    # Hero Header & Footer Status
    if (-not $hasSteam) {
        $c['HeroTitleText'].Text    = S 'HeroMissingSteam'
        $c['FooterStatusText'].Text = S 'FooterNoSteam'
    } elseif ($script:WatchPhase -eq 'waiting_start') {
        $c['HeroTitleText'].Text    = S 'HeroWaiting'
        $c['FooterStatusText'].Text = S 'FooterWaiting'
    } elseif ($script:WatchPhase -eq 'playing') {
        $c['HeroTitleText'].Text    = S 'HeroPlaying'
        $c['FooterStatusText'].Text = S 'FooterPlaying'
    } elseif ($d2Running) {
        $c['HeroTitleText'].Text    = S 'HeroGameOpen'
        $c['FooterStatusText'].Text = S 'FooterGameOpen'
    } elseif ($nvBug) {
        $c['HeroTitleText'].Text    = S 'HeroBugNv'
        $c['FooterStatusText'].Text = S 'FooterReady'
    } else {
        $c['HeroTitleText'].Text    = S 'HeroReady'
        $c['FooterStatusText'].Text = S 'FooterReady'
    }

    $script:LastNvBug    = $nvBug
    $script:LastNvNoProf = $noProf

    # Buttons
    $isIdle = ($script:WatchPhase -eq 'idle')
    $c['BtnPlay'].Content          = if ($isIdle) { S 'BtnPlayIdle' } else { S 'BtnPlayActive' }
    $c['BtnPlay'].IsEnabled        = ($isIdle -and $hasSteam)
    $c['BtnSteamBrowse'].IsEnabled = $isIdle
    $c['BtnRestoreOverlay'].IsEnabled = ($script:BackupCount -gt 0) -or (-not $isIdle)

    if (($script:CurrentTab -eq 'diag') -or $ForceHw -or $SelfTest -or $script:HwFullLoaded) {
        Refresh-Diagnostics $false
    }
}

function Apply-Language {
    $c['TitleText'].Text         = S 'Title'
    $c['SubtitleText'].Text      = S 'Subtitle'
    $c['AdminPillText'].Text     = S 'AdminPill'
    $c['BtnElevateTop'].Content  = S 'BtnElevate'
    $c['TabHomeBtn'].Content     = S 'TabHome'
    $c['TabDiagBtn'].Content     = S 'TabDiag'
    $c['TabGuideBtn'].Content    = S 'TabGuide'
    $c['TabChangelogBtn'].Content= S 'TabChangelog'
    $c['SafeNoteText'].Text      = S 'SafeNote'
    $c['AuthorCreditText'].Text  = S 'AuthorCredit'

    $c['DiagHeroTitle'].Text     = S 'DiagHeroTitle'
    $c['DiagHeroSub'].Text       = S 'DiagHeroSub'
    $c['BtnDiagRecheck'].Content = S 'BtnDiagRecheck'
    $c['DiagGpuLbl'].Text        = S 'DiagGpuLbl'
    $c['DiagDrvLbl'].Text        = S 'DiagDrvLbl'
    $c['DiagCpuLbl'].Text        = S 'DiagCpuLbl'
    $c['DiagRamLbl'].Text        = S 'DiagRamLbl'
    $c['DiagOsLbl'].Text         = S 'DiagOsLbl'
    $c['ChkSteamTitle'].Text     = S 'DiagChkSteamTitle'
    $c['BtnDiagSteamChange'].Content = S 'BtnDiagChange'
    $c['ChkOvTitle'].Text        = S 'DiagChkOvTitle'
    $c['ChkNvTitle'].Text        = S 'DiagChkNvTitle'
    $c['ChkProcTitle'].Text      = S 'DiagChkProcTitle'
    $c['DiagHelpTitle'].Text     = S 'DiagHelpTitle'
    $c['DiagHelpBody'].Text      = S 'DiagHelpBody'
    $c['BtnCopyDiag'].Content    = S 'BtnCopyDiag'
    $c['BtnOpenSteamDir'].Content = S 'BtnOpenSteamDir'

    $c['SubDiagStatusBtn'].Content = S 'DiagSubStatus'
    $c['SubDiagFgBtn'].Content     = S 'DiagSubFg'
    $c['FgHeroTitle'].Text         = S 'FgHeroTitle'
    $c['FgHeroSub'].Text           = S 'FgHeroSub'
    $c['BtnFgRecheck'].Content     = S 'BtnFgRecheck'
    $c['FgRecPrefixText'].Text     = S 'FgRecPrefix'
    $c['FgSmTitle'].Text           = S 'FgSmTitle'
    $c['FgAfmfTitle'].Text         = S 'FgAfmfTitle'
    $c['FgHagsTitle'].Text         = S 'FgHagsTitle'
    $c['FgNvAppTitle'].Text        = S 'FgNvAppTitle'
    $c['FgLsTitle'].Text           = S 'FgLsTitle'

    $c['SumHeaderText'].Text     = S 'SumHeader'
    $c['SumSteamLbl'].Text       = S 'SumSteamLbl'
    $c['SumGpuLbl'].Text         = S 'SumGpuLbl'
    $c['SumNvLbl'].Text          = S 'SumNvLbl'
    $c['SumAcLbl'].Text          = S 'SumAcLbl'
    $c['SumAcVal'].Text          = S 'SumAcVal'

    $c['Card1TitleText'].Text    = S 'Card1Title'
    $c['Card1DescText'].Text     = S 'Card1Desc'
    $c['BtnSteamBrowse'].Content = S 'BtnSteamBrowse'

    $c['Card2TitleText'].Text    = S 'Card2Title'
    $c['OptionalTagText'].Text   = S 'OptionalTag'
    $c['ChkNvFixText'].Text      = S 'ChkNvFixLabel'

    $c['BtnRestoreOverlay'].Content = S 'BtnRestoreOverlay'
    $c['BtnRefresh'].Content     = S 'BtnRefresh'
    $c['LogHeaderText'].Text     = S 'LogHeader'

    $c['Guide1Title'].Text       = S 'Guide1Title'
    $c['Guide1Body'].Text        = S 'Guide1Body'
    $c['Guide2Title'].Text       = S 'Guide2Title'
    $c['Guide2Body'].Text        = S 'Guide2Body'
    $c['Guide3Title'].Text       = S 'Guide3Title'
    $c['Guide3Body'].Text        = S 'Guide3Body'
    $c['Ver31Title'].Text        = S 'Ver31Title'
    $c['Ver31Body'].Text         = S 'Ver31Body'
    $c['Ver3Title'].Text         = S 'Ver3Title'
    $c['Ver3Body'].Text          = S 'Ver3Body'
    $c['VerPrevTitle'].Text      = S 'VerPrevTitle'
    $c['VerPrevBody'].Text       = S 'VerPrevBody'

    $c['BtnLangRu'].Style = $window.FindResource($(if ($script:Lang -eq 'ru') { 'LangOnBtn' } else { 'LangOffBtn' }))
    $c['BtnLangEn'].Style = $window.FindResource($(if ($script:Lang -eq 'en') { 'LangOnBtn' } else { 'LangOffBtn' }))

    Update-TabStyles
    Refresh-AllStatus
}

# ---------------------------------------------------------------------------
# 6. Watch Timer & Launch / Restore Flows
# ---------------------------------------------------------------------------
$watchTimer = New-Object System.Windows.Threading.DispatcherTimer
$watchTimer.Interval = [TimeSpan]::FromSeconds(2)
$watchTimer.Add_Tick({
    $d2Up = [bool](Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue)
    if ($script:WatchPhase -eq 'waiting_start') {
        if ($d2Up) {
            $script:WatchPhase = 'playing'
            $script:ExitTicks  = 0
            Add-Log (S 'LogD2Detected')
            Refresh-AllStatus
            $window.WindowState = 'Minimized'
            return
        }
        $script:WaitTicks++
        if ($script:WaitTicks -ge 90) {
            $watchTimer.Stop()
            $script:WatchPhase = 'idle'
            Add-Log (S 'LogWatchTimeout')
            Restore-SteamOverlayFilesSilent $script:SteamDir | Out-Null
            Refresh-AllStatus
        }
    } elseif ($script:WatchPhase -eq 'playing') {
        if ($d2Up) {
            $script:ExitTicks = 0
        } else {
            $script:ExitTicks++
            if ($script:ExitTicks -ge 2) {
                $watchTimer.Stop()
                $script:WatchPhase = 'idle'
                $r = Restore-SteamOverlayFilesSilent $script:SteamDir
                if ($r.Remaining -gt 0) {
                    Add-Log ((S 'LogRestorePartial') -f $r.Remaining)
                } else {
                    Add-Log ((S 'LogAutoRestored') -f $r.Restored)
                }
                Refresh-AllStatus
            }
        }
    } else {
        $watchTimer.Stop()
    }
})

function Invoke-ManualRestore {
    $watchTimer.Stop()
    $script:WatchPhase = 'idle'
    $r = Restore-SteamOverlayFilesSilent $script:SteamDir
    if ($r.Remaining -gt 0) {
        Add-Log ((S 'LogRestorePartial') -f $r.Remaining)
    } else {
        Add-Log ((S 'LogManualRestored') -f $r.Restored)
    }
    Refresh-AllStatus
}

function Invoke-PlayFlow {
    if (-not (Test-Path -LiteralPath (Join-Path $script:SteamDir 'steam.exe'))) {
        Add-Log (S 'LogNoSteam')
        return
    }
    if (Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue) {
        if (-not $SelfTest) {
            [System.Windows.MessageBox]::Show((S 'MsgGameOpenBody'), (S 'MsgGameOpenTitle'), 'OK', 'Warning') | Out-Null
        }
        Refresh-AllStatus
        return
    }
    if (-not (Test-SteamDirWritable)) {
        if (-not (Test-IsAdmin)) {
            $ask = [System.Windows.MessageBox]::Show(((S 'MsgNeedAdminBody') -f $script:SteamDir), (S 'MsgNeedAdminTitle'), 'YesNo', 'Question')
            if ($ask -eq 'Yes' -and $env:BAT_SELF -and (Test-Path -LiteralPath $env:BAT_SELF)) {
                try {
                    Start-Process -FilePath $env:BAT_SELF -Verb RunAs
                    $window.Close()
                } catch {}
            }
        } else {
            Add-Log "No write access to Steam folder: $($script:SteamDir)"
        }
        return
    }

    $c['BtnPlay'].IsEnabled           = $false
    $c['BtnSteamBrowse'].IsEnabled    = $false
    $c['BtnRestoreOverlay'].IsEnabled = $false

    try {
        # 1. Check present overlay files
        $hasPresentOverlay = (@($overlayFiles | Where-Object { Test-Path -LiteralPath (Join-Path $script:SteamDir $_) }).Count -gt 0)
        $procState = Get-SteamProcState

        if ($hasPresentOverlay -or ($procState.Running -and -not $procState.HasNoVerify)) {
            if (-not (Stop-SteamGracefully)) {
                Refresh-AllStatus
                return
            }
        }

        if ($hasPresentOverlay) {
            $moved = Hide-SteamOverlayFiles $script:SteamDir
            Add-Log ((S 'LogOverlayHidden') -f $moved)
        }

        # 2. Optional RTX 40/50 Smooth Motion bug reset (only if supported AND user checked it)
        if ($script:IsRtx4050 -and $c['ChkNvFix'].IsChecked) {
            Ensure-NvApiLoaded
            $res = [D2GuiNvDrsV3]::InspectOrFix($true)
            if ($res.Ok) {
                Add-Log (S 'LogNvCleared')
            } else {
                Add-Log ((S 'LogNvWarn') -f $res.Error)
            }
        }

        # 3. Start Steam non-elevated with -noverifyfiles if needed
        $procAfter = Get-SteamProcState
        if (-not $procAfter.Running) {
            Add-Log (S 'LogLaunchSteam')
            Launch-SteamNoOverlayNonElevated | Out-Null
        }

        # 4. Launch Destiny 2 and arm auto-restore watcher
        Add-Log (S 'LogLaunchD2')
        Launch-Destiny2NonElevated

        $script:WatchPhase = 'waiting_start'
        $script:WaitTicks  = 0
        $script:ExitTicks  = 0
        Refresh-AllStatus
        $watchTimer.Start()
    } catch {
        Add-Log ("Error: " + $_.Exception.Message)
        Restore-SteamOverlayFilesSilent $script:SteamDir | Out-Null
        $script:WatchPhase = 'idle'
        Refresh-AllStatus
    }
}

# ---------------------------------------------------------------------------
# 7. Event Wiring
# ---------------------------------------------------------------------------
$window.Add_Loaded({
    $wa = [System.Windows.SystemParameters]::WorkArea
    $window.MaxHeight = [Math]::Max(460, $wa.Height - 24)
    $window.Height    = [Math]::Min(560, $window.MaxHeight)
    $window.Left      = $wa.Left + ($wa.Width - $window.Width) / 2
    $window.Top       = $wa.Top + ($wa.Height - $window.Height) / 2
})

$window.Add_ContentRendered({
    if (-not $script:HwFullLoaded) {
        $window.Dispatcher.BeginInvoke(
            [System.Windows.Threading.DispatcherPriority]::Background,
            [Action]{
                if (-not $script:HwFullLoaded) {
                    Refresh-Diagnostics $false
                }
            }
        ) | Out-Null
    }
})

$window.Add_Closing({
    if ($script:WatchPhase -ne 'idle') {
        if (Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue) {
            $ans = [System.Windows.MessageBox]::Show((S 'MsgClosePlayBody'), (S 'MsgClosePlayTitle'), 'YesNo', 'Warning')
            if ($ans -ne 'Yes') {
                $_.Cancel = $true
                return
            }
            $watchTimer.Stop()
            $script:WatchPhase = 'idle'
        } else {
            $watchTimer.Stop()
            $script:WatchPhase = 'idle'
            Restore-SteamOverlayFilesSilent $script:SteamDir | Out-Null
        }
    }
})

$c['TitleBar'].Add_MouseLeftButtonDown({
    if ($_.ButtonState -eq [System.Windows.Input.MouseButtonState]::Pressed) { $window.DragMove() }
})
$c['BtnMin'].Add_Click({ $window.WindowState = 'Minimized' })
$c['BtnClose'].Add_Click({ $window.Close() })

$c['BtnLangRu'].Add_Click({ $script:Lang = 'ru'; Apply-Language })
$c['BtnLangEn'].Add_Click({ $script:Lang = 'en'; Apply-Language })
$c['TabHomeBtn'].Add_Click({ $script:CurrentTab = 'home'; Update-TabStyles })
$c['TabDiagBtn'].Add_Click({
    $script:CurrentTab = 'diag'
    Update-TabStyles
    Refresh-Diagnostics $false
})
$c['TabGuideBtn'].Add_Click({ $script:CurrentTab = 'guide'; Update-TabStyles })
$c['TabChangelogBtn'].Add_Click({ $script:CurrentTab = 'changelog'; Update-TabStyles })
$c['BtnVerPill'].Add_Click({ $script:CurrentTab = 'changelog'; Update-TabStyles })

$c['BtnElevateTop'].Add_Click({
    if ($env:BAT_SELF -and (Test-Path -LiteralPath $env:BAT_SELF)) {
        try {
            Start-Process -FilePath $env:BAT_SELF -Verb RunAs
            $window.Close()
        } catch {}
    }
})

function Invoke-BrowseSteamFolder {
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = S 'SteamBrowsePrompt'
    if ($script:SteamDir -and (Test-Path -LiteralPath $script:SteamDir)) {
        $dlg.SelectedPath = $script:SteamDir
    }
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $picked = $dlg.SelectedPath.TrimEnd('\')
        if (Test-Path -LiteralPath (Join-Path $picked 'steam.exe')) {
            $script:SteamDir = $picked
            Refresh-AllStatus
            Add-Log ((S 'Card1PathPrefix') + $script:SteamDir)
        } else {
            $foundSteam = $null
            $cur = $picked
            for ($i = 0; $i -lt 4; $i++) {
                $parent = Split-Path -Parent $cur
                if (-not $parent -or $parent -eq $cur) { break }
                $cur = $parent.TrimEnd('\')
                if (Test-Path -LiteralPath (Join-Path $cur 'steam.exe')) {
                    $foundSteam = $cur
                    break
                }
            }
            if ($foundSteam) {
                $script:SteamDir = $foundSteam
                Refresh-AllStatus
                Add-Log ((S 'LogSteamAutoParent') -f $foundSteam)
            } else {
                $script:SteamDir = $picked
                Refresh-AllStatus
                Add-Log ((S 'LogSteamWrongDir') -f $picked)
            }
        }
    }
}

$copyResetTimer = New-Object System.Windows.Threading.DispatcherTimer
$copyResetTimer.Interval = [TimeSpan]::FromSeconds(2)
$copyResetTimer.Add_Tick({
    $copyResetTimer.Stop()
    $c['BtnCopyDiag'].Content = S 'BtnCopyDiag'
})

$script:BtnFeedbackTimers = @{}
function Invoke-RecheckButton($btn, [string]$idleKey, [string]$doneKey, [bool]$forceHw, [string]$logKey) {
    if ($script:BtnFeedbackTimers.ContainsKey($btn.Name)) {
        $script:BtnFeedbackTimers[$btn.Name].Stop()
    }
    $btn.IsEnabled = $false
    $btn.Content   = S 'BtnChecking'
    $btn.ClearValue([System.Windows.Controls.Control]::ForegroundProperty)
    $btn.ClearValue([System.Windows.Controls.Control]::BorderBrushProperty)
    $window.Cursor = [System.Windows.Input.Cursors]::Wait
    Pump-UI
    try {
        Refresh-AllStatus $forceHw
        Add-Log (S $logKey)
    } finally {
        $window.Cursor = $null
        $btn.IsEnabled = $true
    }
    $btn.Content     = S $doneKey
    $btn.Foreground  = '#4ADE80'
    $btn.BorderBrush = '#22C55E'
    $t = New-Object System.Windows.Threading.DispatcherTimer
    $t.Interval = [TimeSpan]::FromMilliseconds(1600)
    $t.Tag = @{ Btn = $btn; Key = $idleKey }
    $t.Add_Tick({
        param($sender, $e)
        $sender.Stop()
        $info = $sender.Tag
        $info.Btn.Content = S $info.Key
        $info.Btn.ClearValue([System.Windows.Controls.Control]::ForegroundProperty)
        $info.Btn.ClearValue([System.Windows.Controls.Control]::BorderBrushProperty)
    })
    $script:BtnFeedbackTimers[$btn.Name] = $t
    $t.Start()
}

$c['BtnSteamBrowse'].Add_Click({ Invoke-BrowseSteamFolder })
$c['BtnDiagSteamChange'].Add_Click({ Invoke-BrowseSteamFolder })
$c['SubDiagStatusBtn'].Add_Click({ $script:DiagSubTab = 'status'; Update-TabStyles })
$c['SubDiagFgBtn'].Add_Click({ $script:DiagSubTab = 'fg'; Update-TabStyles })
$c['BtnDiagRecheck'].Add_Click({ Invoke-RecheckButton $c['BtnDiagRecheck'] 'BtnDiagRecheck' 'BtnCheckedDone' $true 'LogDiagRechecked' })
$c['BtnFgRecheck'].Add_Click({ Invoke-RecheckButton $c['BtnFgRecheck'] 'BtnFgRecheck' 'BtnCheckedDone' $false 'LogDiagRechecked' })
$c['BtnCopyDiag'].Add_Click({
    try {
        [System.Windows.Clipboard]::SetText((Build-DiagReportText))
        Add-Log (S 'LogDiagCopied')
        $c['BtnCopyDiag'].Content = S 'BtnCopyDiagDone'
        $copyResetTimer.Stop()
        $copyResetTimer.Start()
    } catch {
        Add-Log ("Clipboard error: " + $_.Exception.Message)
    }
})
$c['BtnOpenSteamDir'].Add_Click({
    if (Test-Path -LiteralPath $script:SteamDir) {
        Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$($script:SteamDir)`""
    }
})

$c['ChkNvFix'].Add_Click({ Refresh-AllStatus })
$c['BtnPlay'].Add_Click({ Invoke-PlayFlow })
$c['BtnRestoreOverlay'].Add_Click({ Invoke-ManualRestore })
$c['BtnRefresh'].Add_Click({ Invoke-RecheckButton $c['BtnRefresh'] 'BtnRefresh' 'BtnRefreshedDone' $false 'LogRefreshed' })

Apply-Language
Add-Log ("$($script:AppVersion) — " + (S 'LogReady'))

# ---------------------------------------------------------------------------
# 8. Headless SelfTest & PNG Preview (with isolated dummy overlay roundtrip!)
# ---------------------------------------------------------------------------
if ($SelfTest) {
    if ($env:D2_TAB -in @('home','diag','guide','changelog')) {
        $script:CurrentTab = $env:D2_TAB
    }
    if ($env:D2_SUBTAB -in @('status','fg')) {
        $script:DiagSubTab = $env:D2_SUBTAB
    }
    Update-TabStyles
    $root = $c['RootBorder']
    $root.Measure([System.Windows.Size]::new(820, 560))
    $root.Arrange([System.Windows.Rect]::new(0, 0, 820, 560))
    $root.UpdateLayout()

    if ($PreviewPath) {
        $dir = Split-Path -Parent $PreviewPath
        if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(820, 560, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
        $rtb.Render($root)
        $encPng = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $encPng.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
        $fs = [System.IO.File]::Open($PreviewPath, [System.IO.FileMode]::Create)
        try { $encPng.Save($fs) } finally { $fs.Dispose() }
    }

    # Isolated roundtrip test in %TEMP% (never touches real Steam files)
    $tmpTestDir = Join-Path $env:TEMP ("D2Selftest_" + $PID)
    $roundtripOk = 'FAIL'
    try {
        New-Item -ItemType Directory -Path $tmpTestDir -Force | Out-Null
        foreach ($f in $overlayFiles) {
            [System.IO.File]::WriteAllText((Join-Path $tmpTestDir $f), 'dummy')
        }
        $movedCnt = Hide-SteamOverlayFiles $tmpTestDir
        $rootAfterHide = @($overlayFiles | Where-Object { Test-Path -LiteralPath (Join-Path $tmpTestDir $_) }).Count
        $bakAfterHide  = @(Get-ChildItem -LiteralPath (Join-Path $tmpTestDir 'overlay_backup') -File).Count
        $restRes       = Restore-SteamOverlayFilesSilent $tmpTestDir
        $rootAfterRest = @($overlayFiles | Where-Object { Test-Path -LiteralPath (Join-Path $tmpTestDir $_) }).Count
        $bakExists     = Test-Path -LiteralPath (Join-Path $tmpTestDir 'overlay_backup')
        if ($movedCnt -eq 8 -and $rootAfterHide -eq 0 -and $bakAfterHide -eq 8 -and $restRes.Restored -eq 8 -and $restRes.Remaining -eq 0 -and $rootAfterRest -eq 8 -and -not $bakExists) {
            $roundtripOk = 'OK'
        }
    } finally {
        Remove-Item -LiteralPath $tmpTestDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    Write-Output ("SELFTEST_OK Lang='{0}' GpuMode='{1}' Steam='{2}' NvPill='{3}' ChkEnabled='{4}' DummyRoundtrip='{5}'" -f `
        $script:Lang, $script:GpuMode, $c['SteamStatusText'].Text, $c['GpuCompatText'].Text, $c['ChkNvFix'].IsEnabled, $roundtripOk)
    exit 0
}

$window.ShowDialog() | Out-Null

} catch {
    if ($SelfTest) {
        Write-Error $_.Exception.Message
        exit 1
    }
    [System.Windows.MessageBox]::Show("Startup error: $($_.Exception.Message)", "Destiny 2 FPS Fix Kit", "OK", "Error") | Out-Null
    exit 1
}
