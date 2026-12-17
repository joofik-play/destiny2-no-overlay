@echo off
rem Version: v3.0 (2026-12-17)
rem Author: joofik.play (Discord DM)
chcp 65001 >nul
setlocal EnableExtensions
title Destiny 2 FPS Fix Kit v3.0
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
$script:AppVersion = 'v3.0'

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
        Title              = 'Destiny 2 — без оверлея'
        Subtitle           = 'Прячет оверлей Steam на время игры и возвращает обратно после выхода'
        AdminPill          = 'Админ'
        BtnElevate         = 'От админа'
        TabHome            = 'Запуск'
        TabGuide           = 'Как работает'
        TabChangelog       = 'Версии'
        SafeNote           = 'BattlEye не трогается, код открыт в Блокноте'
        AuthorCredit       = 'Автор: joofik.play (Discord DM)'

        BannerExternalGame = 'Destiny 2 уже запущена — закрой игру перед запуском отсюда.'
        BannerWaiting      = 'Оверлей спрятан. Жду запуска Destiny 2 — не закрывай окно, после выхода всё вернётся само.'
        BannerPlaying      = 'Destiny 2 запущена без оверлея. Как выйдешь из игры, файлы оверлея тихо вернутся на место.'

        Card1Title         = 'Оверлей Steam'
        Card1Desc          = 'Убирает 8 файлов оверлея в overlay_backup, запускает Steam с -noverifyfiles и Destiny 2, а после выхода возвращает всё назад.'
        Card1PathPrefix    = 'Папка Steam: '
        BtnSteamBrowse     = 'Выбрать...'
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

        BtnPlayIdle        = 'Играть в Destiny 2'
        BtnPlayActive      = 'Destiny 2 запущена, жду выхода...'
        BtnRestoreOverlay  = 'Вернуть оверлей'
        BtnRefresh         = 'Обновить'
        LogHeader          = 'Журнал'

        Guide1Title        = 'Что происходит после нажатия кнопки'
        Guide1Body         = "- Переносит 8 файлов оверлея Steam во временную папку overlay_backup (настройки Steam, VDF, мышь и cvars.xml не трогаются).`n- Только если у тебя RTX 40/50 и отмечена галочка NVIDIA на вкладке «Запуск»: сбрасывает застрявший лимит кадров в профиле драйвера Destiny 2.`n- Запускает Steam с ключом -noverifyfiles и открывает Destiny 2, не создавая лишних ярлыков на Рабочем столе.`n- Сворачивается на время игры, а после выхода из Destiny 2 тихо возвращает файлы оверлея на место без перезапуска Steam."
        Guide2Title        = 'Нужно ли включать галочку NVIDIA'
        Guide2Body         = "- Для AMD, Intel или старых NVIDIA (RTX 20/30 и ниже) — нет, лаунчер сам заблокирует пункт.`n- Для RTX 40/50 без генерации кадров Smooth Motion — тоже оставляй выключенной.`n- Ставь её только если включаешь Smooth Motion в NVIDIA App и ловишь просадки FPS."
        Guide3Title        = 'Про античит и автора'
        Guide3Body         = "- Файлы Destiny 2 и BattlEye не меняются. Весь скрипт открывается в обычном Блокноте.`n- Автор: joofik.play (Discord для связи в ЛС)"

        Ver3Title          = 'v3.0 (2026-12-17) — Текущая версия'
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
        Title              = 'Destiny 2 — No Overlay'
        Subtitle           = 'Hides Steam overlay while you play and puts it back when you exit'
        AdminPill          = 'Admin'
        BtnElevate         = 'Run as Admin'
        TabHome            = 'Launch'
        TabGuide           = 'How It Works'
        TabChangelog       = 'Versions'
        SafeNote           = 'BattlEye untouched, open-source batch script'
        AuthorCredit       = 'Author: joofik.play (Discord DM)'

        BannerExternalGame = 'Destiny 2 is already running — close the game before launching from here.'
        BannerWaiting      = 'Overlay hidden. Waiting for Destiny 2 to start — keep this window open so files restore automatically.'
        BannerPlaying      = 'Destiny 2 is running without overlay. Files will quietly restore when you exit the game.'

        Card1Title         = 'Steam Overlay'
        Card1Desc          = 'Moves 8 overlay files to overlay_backup, launches Steam with -noverifyfiles and Destiny 2, then restores everything on exit.'
        Card1PathPrefix    = 'Steam folder: '
        BtnSteamBrowse     = 'Browse...'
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

        BtnPlayIdle        = 'Play Destiny 2'
        BtnPlayActive      = 'Destiny 2 is running, waiting for exit...'
        BtnRestoreOverlay  = 'Restore overlay'
        BtnRefresh         = 'Refresh'
        LogHeader          = 'Log'

        Guide1Title        = 'What happens when you click Play'
        Guide1Body         = "- Moves 8 Steam overlay files into overlay_backup (Steam VDF configs, mouse settings, and cvars.xml are untouched).`n- Only if you have an RTX 40/50 and checked the NVIDIA box on the Launch tab: clears the stuck frame-rate limiter in the Destiny 2 driver profile.`n- Starts Steam with -noverifyfiles and launches Destiny 2 without leaving Desktop shortcuts.`n- Minimizes while you play and silently restores the overlay files when Destiny 2 closes without restarting Steam."
        Guide2Title        = 'Should you check the NVIDIA box'
        Guide2Body         = "- AMD, Intel, or older NVIDIA (RTX 20/30): no, the launcher locks it automatically.`n- RTX 40/50 without Smooth Motion: leave it unchecked.`n- Check it only if you turn on Smooth Motion in NVIDIA App and see FPS drops."
        Guide3Title        = 'Anti-cheat and author'
        Guide3Body         = "- Destiny 2 files and BattlEye are never modified. Full script is readable in Notepad.`n- Author: joofik.play (Discord DM)"

        Ver3Title          = 'v3.0 (2026-12-17) — Current version'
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
# 3. WPF UI Layout (v3.0 — Minimal Launcher + Optional GPU-Aware NVIDIA Card)
# ---------------------------------------------------------------------------
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Destiny 2"
        Width="720" Height="590"
        WindowStartupLocation="CenterScreen"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ResizeMode="NoResize" UseLayoutRounding="True" SnapsToDevicePixels="True"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType"
        FontFamily="Segoe UI Variable Text, Segoe UI">

    <Window.Resources>
        <SolidColorBrush x:Key="BgWindow" Color="#101714"/>
        <SolidColorBrush x:Key="BgCard" Color="#17231E"/>
        <SolidColorBrush x:Key="BgOptionalCard" Color="#131D19"/>
        <SolidColorBrush x:Key="BgLog" Color="#0C1210"/>
        <SolidColorBrush x:Key="BorderCard" Color="#263B32"/>
        <SolidColorBrush x:Key="TextMain" Color="#EDF5F1"/>
        <SolidColorBrush x:Key="TextSub" Color="#A6BEB3"/>
        <SolidColorBrush x:Key="TextMuted" Color="#839E91"/>

        <Style x:Key="DarkBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#D5E5DD"/>
            <Setter Property="Background" Value="#18241F"/>
            <Setter Property="BorderBrush" Value="#2B4037"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="12,6"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="5"
                                Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#203029"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#3A594C"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#141F1A"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.46"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="GhostBtn" TargetType="Button" BasedOn="{StaticResource DarkBtn}">
            <Setter Property="Background" Value="#18241F"/>
            <Setter Property="BorderBrush" Value="#2B4037"/>
            <Setter Property="Foreground" Value="#D5E5DD"/>
        </Style>

        <Style x:Key="TabBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#93ACA0"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderBrush" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0,0,0,2"/>
            <Setter Property="Padding" Value="12,6"/>
            <Setter Property="FontFamily" Value="Bahnschrift"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Foreground" Value="#EDF5F1"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="TabActiveBtn" TargetType="Button" BasedOn="{StaticResource TabBtn}">
            <Setter Property="BorderBrush" Value="#36A372"/>
            <Setter Property="Foreground" Value="#EDF5F1"/>
        </Style>

        <Style x:Key="PrimaryBtn" TargetType="Button">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="#1B6E4B"/>
            <Setter Property="BorderBrush" Value="#2A8A62"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="18,10"/>
            <Setter Property="FontFamily" Value="Bahnschrift"/>
            <Setter Property="FontSize" Value="15"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" CornerRadius="5"
                                Background="{TemplateBinding Background}"
                                BorderBrush="{TemplateBinding BorderBrush}"
                                BorderThickness="{TemplateBinding BorderThickness}"
                                Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#207E56"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#37A376"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#165C3E"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="Bd" Property="Background" Value="#154A34"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#22684B"/>
                                <Setter Property="Foreground" Value="#D2E6DC"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="LangOnBtn" TargetType="Button" BasedOn="{StaticResource DarkBtn}">
            <Setter Property="Padding" Value="8,3"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Background" Value="#1B362B"/>
            <Setter Property="BorderBrush" Value="#36A372"/>
            <Setter Property="Foreground" Value="#EDF5F1"/>
        </Style>

        <Style x:Key="LangOffBtn" TargetType="Button" BasedOn="{StaticResource GhostBtn}">
            <Setter Property="Padding" Value="8,3"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderBrush" Value="#253830"/>
            <Setter Property="Foreground" Value="#93ACA0"/>
        </Style>

        <Style x:Key="VerPillBtn" TargetType="Button" BasedOn="{StaticResource GhostBtn}">
            <Setter Property="Padding" Value="6,1"/>
            <Setter Property="FontSize" Value="11"/>
            <Setter Property="Foreground" Value="#8CC8AC"/>
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderBrush" Value="#2A4439"/>
        </Style>

        <Style x:Key="WinCtrlBtn" TargetType="Button">
            <Setter Property="Width" Value="28"/>
            <Setter Property="Height" Value="26"/>
            <Setter Property="Foreground" Value="#94AEA2"/>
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
                                <Setter TargetName="Bd" Property="Background" Value="#203029"/>
                                <Setter Property="Foreground" Value="#EDF5F1"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="StatusPillBorder" TargetType="Border">
            <Setter Property="CornerRadius" Value="4"/>
            <Setter Property="Padding" Value="9,3"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="VerticalAlignment" Value="Center"/>
        </Style>

        <Style x:Key="DarkCheck" TargetType="CheckBox">
            <Setter Property="Foreground" Value="#D6E6DE"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Border x:Name="Box" Width="15" Height="15" CornerRadius="3"
                                    Background="#0E1713" BorderBrush="#416154" BorderThickness="1.5"
                                    Margin="0,0,8,0" VerticalAlignment="Center">
                                <Path x:Name="CheckMark" Data="M 2,5.5 L 4.5,8 L 9.5,2.5"
                                      Stroke="#FFFFFF" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round"
                                      HorizontalAlignment="Center" VerticalAlignment="Center" Visibility="Collapsed"/>
                            </Border>
                            <ContentPresenter VerticalAlignment="Center"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="Box" Property="Background" Value="#1F7A53"/>
                                <Setter TargetName="Box" Property="BorderBrush" Value="#38A173"/>
                                <Setter TargetName="CheckMark" Property="Visibility" Value="Visible"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.64"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Border x:Name="RootBorder" CornerRadius="8" Background="{StaticResource BgWindow}"
            BorderBrush="#273B32" BorderThickness="1" ClipToBounds="True">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>

            <!-- Custom Draggable Title Bar -->
            <Border x:Name="TitleBar" Grid.Row="0" Background="#131C18" CornerRadius="7,7,0,0"
                    BorderBrush="#213029" BorderThickness="0,0,0,1" Padding="18,12">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>

                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock x:Name="TitleText" Text="Destiny 2 — без оверлея"
                                       FontFamily="Bahnschrift" Foreground="{StaticResource TextMain}"
                                       FontSize="17" FontWeight="SemiBold" VerticalAlignment="Center"/>
                            <Button x:Name="BtnVerPill" Style="{StaticResource VerPillBtn}" Content="v3.0"
                                    Margin="9,0,0,0" VerticalAlignment="Center"/>
                        </StackPanel>
                        <TextBlock x:Name="SubtitleText"
                                   Text="Прячет оверлей Steam на время игры и возвращает обратно после выхода"
                                   Foreground="{StaticResource TextSub}" FontSize="11.5"
                                   TextTrimming="CharacterEllipsis" Margin="0,3,12,0"/>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,8,0" VerticalAlignment="Center">
                            <Button x:Name="BtnLangRu" Style="{StaticResource LangOnBtn}" Content="RU" Margin="0,0,3,0"/>
                            <Button x:Name="BtnLangEn" Style="{StaticResource LangOffBtn}" Content="EN"/>
                        </StackPanel>
                        <Border x:Name="AdminPill" Background="#163126" BorderBrush="#2B6B50" BorderThickness="1"
                                CornerRadius="4" Padding="8,3" Margin="0,0,8,0" VerticalAlignment="Center" Visibility="Collapsed">
                            <TextBlock x:Name="AdminPillText" Text="Админ" Foreground="#A7DFC5" FontSize="11" FontWeight="SemiBold"/>
                        </Border>
                        <Button x:Name="BtnElevateTop" Style="{StaticResource GhostBtn}" Content="От админа"
                                Padding="8,3" FontSize="11" Margin="0,0,8,0" VerticalAlignment="Center" Visibility="Collapsed"/>
                        <Button x:Name="BtnMin" Style="{StaticResource WinCtrlBtn}" Content="−" Margin="0,0,2,0"/>
                        <Button x:Name="BtnClose" Style="{StaticResource WinCtrlBtn}" Content="×"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- Navigation Tab Bar -->
            <Border Grid.Row="1" Background="#111916" BorderBrush="#213029" BorderThickness="0,0,0,1" Padding="18,0">
                <StackPanel Orientation="Horizontal">
                    <Button x:Name="TabHomeBtn" Style="{StaticResource TabActiveBtn}" Content="Запуск" Margin="0,0,8,0"/>
                    <Button x:Name="TabGuideBtn" Style="{StaticResource TabBtn}" Content="Как работает" Margin="0,0,8,0"/>
                    <Button x:Name="TabChangelogBtn" Style="{StaticResource TabBtn}" Content="Версии"/>
                </StackPanel>
            </Border>

            <!-- Content Panels -->
            <Grid Grid.Row="2" Margin="18,12,18,13">

                <!-- TAB 1: HOME -->
                <Grid x:Name="PageHome" Visibility="Visible">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>

                    <!-- Session / Warning Banner -->
                    <Border x:Name="SessionBanner" Grid.Row="0" Visibility="Collapsed"
                            Background="#2D2415" BorderBrush="#9E6E24" BorderThickness="1"
                            CornerRadius="5" Padding="12,8" Margin="0,0,0,10">
                        <TextBlock x:Name="SessionBannerText" Foreground="#F7D794" FontSize="11.5" FontWeight="SemiBold"
                                   TextWrapping="Wrap"/>
                    </Border>

                    <!-- Card 1: Steam Overlay (Main, for everyone) -->
                    <Border Grid.Row="1" Background="{StaticResource BgCard}" BorderBrush="#2A4439" BorderThickness="1"
                            CornerRadius="6" Padding="15,11" Margin="0,0,0,9">
                        <StackPanel>
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock x:Name="Card1TitleText" Grid.Column="0" Text="Оверлей Steam"
                                           FontFamily="Bahnschrift" Foreground="{StaticResource TextMain}"
                                           FontSize="14.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                <Border x:Name="SteamStatusPill" Grid.Column="1" Style="{StaticResource StatusPillBorder}">
                                    <TextBlock x:Name="SteamStatusText" Text="..." FontSize="11" FontWeight="SemiBold"/>
                                </Border>
                            </Grid>
                            <TextBlock x:Name="Card1DescText" Foreground="#CDE0D7" FontSize="12" TextWrapping="Wrap" Margin="0,6,0,8"/>
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock x:Name="SteamPathText" Grid.Column="0" Foreground="#89A397" FontSize="11.5"
                                           TextTrimming="CharacterEllipsis" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                <Button x:Name="BtnSteamBrowse" Grid.Column="1" Style="{StaticResource GhostBtn}"
                                        Content="Выбрать..." Padding="10,4" FontSize="11.5"/>
                            </Grid>
                        </StackPanel>
                    </Border>

                    <!-- Card 2: NVIDIA Smooth Motion Bug Fix (Optional & GPU-Aware) -->
                    <Border x:Name="NvCard" Grid.Row="2" Background="{StaticResource BgOptionalCard}"
                            BorderBrush="#22332C" BorderThickness="1" CornerRadius="6" Padding="15,11" Margin="0,0,0,12">
                        <StackPanel x:Name="NvCardContent">
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,12,0">
                                    <TextBlock x:Name="Card2TitleText" Text="Фикс NVIDIA Smooth Motion"
                                               FontFamily="Bahnschrift" Foreground="#DDEBE4"
                                               FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                    <TextBlock x:Name="OptionalTagText" Text="(необязательно)"
                                               Foreground="#859E92" FontSize="11" Margin="7,1,0,0" VerticalAlignment="Center"/>
                                </StackPanel>
                                <Border x:Name="GpuCompatPill" Grid.Column="1" Style="{StaticResource StatusPillBorder}" MaxWidth="320">
                                    <TextBlock x:Name="GpuCompatText" Text="..." FontSize="11" FontWeight="SemiBold"
                                               TextTrimming="CharacterEllipsis"/>
                                </Border>
                            </Grid>
                            <TextBlock x:Name="NvDetailText" Foreground="#A2BCB0" FontSize="11.5" TextWrapping="Wrap" Margin="0,6,0,8"/>
                            <CheckBox x:Name="ChkNvFix" Style="{StaticResource DarkCheck}" IsChecked="False">
                                <TextBlock x:Name="ChkNvFixText" TextWrapping="Wrap" MaxWidth="630"/>
                            </CheckBox>
                        </StackPanel>
                    </Border>

                    <!-- Primary Play CTA -->
                    <Button x:Name="BtnPlay" Grid.Row="3" Style="{StaticResource PrimaryBtn}" Height="46" Margin="0,0,0,8"
                            Content="Играть в Destiny 2"/>

                    <!-- Secondary Actions -->
                    <Grid Grid.Row="4" Margin="0,0,0,10">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="8"/>
                            <ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>
                        <Button x:Name="BtnRestoreOverlay" Grid.Column="0" Style="{StaticResource GhostBtn}"
                                Content="Вернуть оверлей"/>
                        <Button x:Name="BtnRefresh" Grid.Column="2" Style="{StaticResource GhostBtn}"
                                Content="Обновить" MinWidth="120"/>
                    </Grid>

                    <!-- Activity Log -->
                    <Border Grid.Row="5" Background="{StaticResource BgLog}" BorderBrush="#1F2E28" BorderThickness="1"
                            CornerRadius="6" Padding="11,8">
                        <Grid>
                            <Grid.RowDefinitions>
                                <RowDefinition Height="Auto"/>
                                <RowDefinition Height="*"/>
                            </Grid.RowDefinitions>
                            <TextBlock x:Name="LogHeaderText" Grid.Row="0" Text="Журнал" Foreground="#7A9488"
                                       FontSize="10.5" FontWeight="SemiBold" Margin="0,0,0,4"/>
                            <TextBox x:Name="LogBox" Grid.Row="1" Background="Transparent" Foreground="#9FB7AC"
                                     BorderThickness="0" IsReadOnly="True" VerticalScrollBarVisibility="Auto"
                                     TextWrapping="Wrap" FontFamily="Cascadia Mono, Consolas" FontSize="11" Focusable="False"/>
                        </Grid>
                    </Border>

                    <!-- Footer Trust Note & Author -->
                    <Grid Grid.Row="6" Margin="2,7,2,0">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>
                        <TextBlock x:Name="SafeNoteText" Grid.Column="0" Text="BattlEye не трогается, код открыт в Блокноте"
                                   Foreground="#7D968A" FontSize="10.5" VerticalAlignment="Center"/>
                        <TextBlock x:Name="AuthorCreditText" Grid.Column="1" Text="Автор: joofik.play (Discord DM)"
                                   Foreground="#7D968A" FontSize="10.5" HorizontalAlignment="Right" VerticalAlignment="Center"/>
                    </Grid>
                </Grid>

                <!-- TAB 2: HOW IT WORKS -->
                <ScrollViewer x:Name="PageGuide" Visibility="Collapsed" VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="0,2,4,2">
                        <Border Background="{StaticResource BgCard}" BorderBrush="{StaticResource BorderCard}" BorderThickness="1" CornerRadius="6" Padding="14,11" Margin="0,0,0,9">
                            <StackPanel>
                                <TextBlock x:Name="Guide1Title" FontFamily="Bahnschrift" Foreground="#9BE2C0" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Guide1Body" Foreground="#D2E5DC" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="{StaticResource BorderCard}" BorderThickness="1" CornerRadius="6" Padding="14,11" Margin="0,0,0,9">
                            <StackPanel>
                                <TextBlock x:Name="Guide2Title" FontFamily="Bahnschrift" Foreground="#A7DFC5" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Guide2Body" Foreground="#D2E5DC" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="{StaticResource BorderCard}" BorderThickness="1" CornerRadius="6" Padding="14,11">
                            <StackPanel>
                                <TextBlock x:Name="Guide3Title" FontFamily="Bahnschrift" Foreground="#F7D794" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Guide3Body" Foreground="#D2E5DC" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- TAB 3: CHANGELOG -->
                <ScrollViewer x:Name="PageChangelog" Visibility="Collapsed" VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="0,2,4,2">
                        <Border Background="{StaticResource BgCard}" BorderBrush="#2A4439" BorderThickness="1" CornerRadius="6" Padding="14,11" Margin="0,0,0,9">
                            <StackPanel>
                                <TextBlock x:Name="Ver3Title" FontFamily="Bahnschrift" Foreground="#9BE2C0" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="Ver3Body" Foreground="#D2E5DC" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                        <Border Background="{StaticResource BgCard}" BorderBrush="{StaticResource BorderCard}" BorderThickness="1" CornerRadius="6" Padding="14,11">
                            <StackPanel>
                                <TextBlock x:Name="VerPrevTitle" FontFamily="Bahnschrift" Foreground="#96B0A4" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <TextBlock x:Name="VerPrevBody" Foreground="#96B0A4" FontSize="12" TextWrapping="Wrap" LineHeight="19"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

            </Grid>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$controlNames = @(
    'RootBorder','TitleBar','TitleText','BtnVerPill','SubtitleText',
    'BtnLangRu','BtnLangEn','AdminPill','AdminPillText','BtnElevateTop','BtnMin','BtnClose',
    'TabHomeBtn','TabGuideBtn','TabChangelogBtn','SafeNoteText',
    'PageHome','PageGuide','PageChangelog',
    'SessionBanner','SessionBannerText',
    'Card1TitleText','SteamStatusPill','SteamStatusText','Card1DescText','SteamPathText','BtnSteamBrowse',
    'NvCard','NvCardContent','Card2TitleText','OptionalTagText','GpuCompatPill','GpuCompatText',
    'NvDetailText','ChkNvFix','ChkNvFixText',
    'BtnPlay','BtnRestoreOverlay','BtnRefresh',
    'LogHeaderText','LogBox','AuthorCreditText',
    'Guide1Title','Guide1Body','Guide2Title','Guide2Body','Guide3Title','Guide3Body',
    'Ver3Title','Ver3Body','VerPrevTitle','VerPrevBody'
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
        'ok'   { $border.Background = '#163126'; $border.BorderBrush = '#2B6B50'; $textBlock.Foreground = '#A7DFC5' }
        'info' { $border.Background = '#152E30'; $border.BorderBrush = '#2B6D70'; $textBlock.Foreground = '#A6E3E6' }
        'warn' { $border.Background = '#2D2415'; $border.BorderBrush = '#9E6E24'; $textBlock.Foreground = '#F7D794' }
        default{ $border.Background = '#1A2520'; $border.BorderBrush = '#2F423A'; $textBlock.Foreground = '#9EB5AA' }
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

function Detect-GpuSupport {
    $hasNvApi = Test-Path -LiteralPath $nvapiDll
    if ($SelfTest -and $env:D2_TEST_GPU) {
        $script:GpuName = $env:D2_TEST_GPU
        $script:IsNvGpu = ($script:GpuName -match 'NVIDIA')
    } else {
        $gpus  = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue)
        $nvGpu = $gpus | Where-Object { $_.Name -match 'NVIDIA' } | Select-Object -First 1
        if ($nvGpu) {
            $script:GpuName = [string]$nvGpu.Name
        } elseif ($gpus.Count -gt 0) {
            $script:GpuName = [string]$gpus[0].Name
        } else {
            $script:GpuName = 'Unknown GPU'
        }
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
    $c['PageGuide'].Visibility     = if ($script:CurrentTab -eq 'guide') { 'Visible' } else { 'Collapsed' }
    $c['PageChangelog'].Visibility = if ($script:CurrentTab -eq 'changelog') { 'Visible' } else { 'Collapsed' }

    $c['TabHomeBtn'].Style      = $window.FindResource($(if ($script:CurrentTab -eq 'home') { 'TabActiveBtn' } else { 'TabBtn' }))
    $c['TabGuideBtn'].Style     = $window.FindResource($(if ($script:CurrentTab -eq 'guide') { 'TabActiveBtn' } else { 'TabBtn' }))
    $c['TabChangelogBtn'].Style = $window.FindResource($(if ($script:CurrentTab -eq 'changelog') { 'TabActiveBtn' } else { 'TabBtn' }))
}

function Refresh-AllStatus {
    $isAdmin = Test-IsAdmin
    $c['AdminPill'].Visibility     = if ($isAdmin) { 'Visible' } else { 'Collapsed' }
    $c['BtnElevateTop'].Visibility = if ($isAdmin) { 'Collapsed' } else { 'Visible' }

    $d2Running = [bool](Get-Process -Name 'destiny2' -ErrorAction SilentlyContinue)

    # Banner
    if ($script:WatchPhase -eq 'waiting_start') {
        $c['SessionBanner'].Visibility  = 'Visible'
        $c['SessionBanner'].Background  = '#152E30'
        $c['SessionBanner'].BorderBrush = '#2B6D70'
        $c['SessionBannerText'].Foreground = '#BEEFEF'
        $c['SessionBannerText'].Text    = S 'BannerWaiting'
    } elseif ($script:WatchPhase -eq 'playing') {
        $c['SessionBanner'].Visibility  = 'Visible'
        $c['SessionBanner'].Background  = '#163126'
        $c['SessionBanner'].BorderBrush = '#2B6B50'
        $c['SessionBannerText'].Foreground = '#B6EAD2'
        $c['SessionBannerText'].Text    = S 'BannerPlaying'
    } elseif ($d2Running) {
        $c['SessionBanner'].Visibility  = 'Visible'
        $c['SessionBanner'].Background  = '#2D2415'
        $c['SessionBanner'].BorderBrush = '#9E6E24'
        $c['SessionBannerText'].Foreground = '#F7D794'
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
    } elseif ($script:WatchPhase -ne 'idle') {
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] (S 'StSteamHidden') 'info'
    } elseif ($script:BackupCount -gt 0) {
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] ((S 'StSteamLeftover') -f $script:BackupCount) 'warn'
    } else {
        Set-Pill $c['SteamStatusPill'] $c['SteamStatusText'] (S 'StSteamReady') 'ok'
    }

    # Card 2: GPU-Aware Optional NVIDIA Fix
    Detect-GpuSupport
    $c['NvCardContent'].Opacity = 1.0
    if ($script:GpuMode -eq 'rtx4050') {
        $c['Card2TitleText'].Foreground = '#DDEBE4'
        $c['NvDetailText'].Foreground   = '#A2BCB0'
        $c['ChkNvFix'].IsEnabled        = ($script:WatchPhase -eq 'idle')
        $nvBug = $false
        $noProf = $false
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
            $c['NvCard'].BorderBrush = '#9E6E24'
            Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeBug') -f $script:GpuName) 'warn'
            $c['NvDetailText'].Text = S 'NvDescBug'
        } elseif ($noProf) {
            $c['NvCard'].BorderBrush = '#22332C'
            Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeOk') -f $script:GpuName) 'ok'
            $c['NvDetailText'].Text = S 'NvDescNoProf'
        } else {
            $c['NvCard'].BorderBrush = '#22332C'
            Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeOk') -f $script:GpuName) 'ok'
            $c['NvDetailText'].Text = S 'NvDescOk'
        }
    } elseif ($script:GpuMode -eq 'old_nv') {
        $c['NvCard'].BorderBrush        = '#22332C'
        $c['Card2TitleText'].Foreground = '#94AEA2'
        $c['NvDetailText'].Foreground   = '#8BA69A'
        $c['ChkNvFix'].IsChecked        = $false
        $c['ChkNvFix'].IsEnabled        = $false
        Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeOldNv') -f $script:GpuName) 'muted'
        $c['NvDetailText'].Text = S 'NvDescOldNv'
    } else {
        $c['NvCard'].BorderBrush        = '#22332C'
        $c['Card2TitleText'].Foreground = '#94AEA2'
        $c['NvDetailText'].Foreground   = '#8BA69A'
        $c['ChkNvFix'].IsChecked        = $false
        $c['ChkNvFix'].IsEnabled        = $false
        Set-Pill $c['GpuCompatPill'] $c['GpuCompatText'] ((S 'GpuBadgeNonNv') -f $script:GpuName) 'muted'
        $c['NvDetailText'].Text = S 'NvDescNonNv'
    }

    # Buttons
    $isIdle = ($script:WatchPhase -eq 'idle')
    $c['BtnPlay'].Content          = if ($isIdle) { S 'BtnPlayIdle' } else { S 'BtnPlayActive' }
    $c['BtnPlay'].IsEnabled        = ($isIdle -and $hasSteam)
    $c['BtnSteamBrowse'].IsEnabled = $isIdle
    $c['BtnRestoreOverlay'].IsEnabled = ($script:BackupCount -gt 0) -or (-not $isIdle)
}

function Apply-Language {
    $c['TitleText'].Text         = S 'Title'
    $c['SubtitleText'].Text      = S 'Subtitle'
    $c['AdminPillText'].Text     = S 'AdminPill'
    $c['BtnElevateTop'].Content  = S 'BtnElevate'
    $c['TabHomeBtn'].Content     = S 'TabHome'
    $c['TabGuideBtn'].Content    = S 'TabGuide'
    $c['TabChangelogBtn'].Content= S 'TabChangelog'
    $c['SafeNoteText'].Text      = S 'SafeNote'
    $c['AuthorCreditText'].Text  = S 'AuthorCredit'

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
    $window.Height    = [Math]::Min(590, $window.MaxHeight)
    $window.Left      = $wa.Left + ($wa.Width - $window.Width) / 2
    $window.Top       = $wa.Top + ($wa.Height - $window.Height) / 2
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

$c['BtnSteamBrowse'].Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.SelectedPath = $script:SteamDir
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $script:SteamDir = $dlg.SelectedPath.TrimEnd('\')
        Refresh-AllStatus
        Add-Log ((S 'Card1PathPrefix') + $script:SteamDir)
    }
})

$c['BtnPlay'].Add_Click({ Invoke-PlayFlow })
$c['BtnRestoreOverlay'].Add_Click({ Invoke-ManualRestore })
$c['BtnRefresh'].Add_Click({ Refresh-AllStatus; Add-Log (S 'LogRefreshed') })

Apply-Language
Add-Log ("$($script:AppVersion) — " + (S 'LogReady'))

# ---------------------------------------------------------------------------
# 8. Headless SelfTest & PNG Preview (with isolated dummy overlay roundtrip!)
# ---------------------------------------------------------------------------
if ($SelfTest) {
    $root = $c['RootBorder']
    $root.Measure([System.Windows.Size]::new(720, 590))
    $root.Arrange([System.Windows.Rect]::new(0, 0, 720, 590))
    $root.UpdateLayout()

    if ($PreviewPath) {
        $dir = Split-Path -Parent $PreviewPath
        if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(720, 590, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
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
