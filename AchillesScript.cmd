::https://github.com/lz57005/AchillesScript

::###Setting#Start#############
::  Just uncomment the string with set  (or comment it back, 
::  only the assignment of the variable is checked, the value is not checked)

::Disable warning before applying
::set NoWarn=1

::Ignore reboot pending status
::set NoPending=1

::Disable backup
::set NoBackup=1

::Do not disable Security App
::set NotDisableSecHealth=1

::Do not disable Security App tray icon (applicable only if NotDisableSecHealth=1)
::set NotHideSystray=1

::Do not disable Security Center Service (if NotDisableSecHealth=1 then NotDisableWscsvc=1 always)
::set NotDisableWscsvc=1

::Do not create tasks in scheduler for re-disabling Defender after major windows updates
::set NotCreateReDisablingTasks=1

::Reboot in SafeMode for restore 
::set Reboot2Safe4Restore=1

::Do not reboot after restore 
::set NoReboot4Restore=1

::Reboot in SafeMode for disabling even if Tamper protection is turned off
::set UseReboot2Safe=1

::Do not reboot after applying the script, not all parameters are fully applied without reboot, works only when UseReboot2Safe is not defined
::set NoReboot=1

::Reset the platform version (rollback to Defender version installed with Windows) while disabling (may conflict with Dism -RestoreHealth, sfc /scannow)
::set ResetPlatform=1

::Show deprecated [4] preset with blocking launch in interface
::set ViewBlock=1

::Try to bypass the Tamper Protection (ignores the enabled state) without rebooting into Safe Mode.
::It works unstable (does not work in Home editions), full disabling usually takes effect after the second reboot, for testing or broken systems where it is not possible to disable the Tamper Protection or reboot into Safe Mode, or just for fun
::set TryBypassTamper=1

::Disable AppLocker services
::set DisableAppLocker=1

::Disable Code Integrity Policies (*.cip)
::set DisableCIPolicies=1

::NOTE: {60FD87F8-4593-44A0-91B0-2E0DA022F248}.cip is now skipped if exists because it can break boot
::NOTE: {0283AC0F-FFF1-49AE-ADA1-8A933130CAD6}.cip is now skipped if exists because it can break Store Apps installation

::Disable App Control Policies *.p7b (only if DisableCIPolicies=1)
::set DisablePkcsPolicies=1

::NOTE: Enabling hypervisor (any Hyper-V components) after disabling pkcs policies will break boot
::WARNING: Future windows updates may add new non-disableable policies that could break something too

::###Setting#End#############

@echo off
cls
chcp 65001
color 0F
mode 120,30
set "curver=4.1.0"
set "asv=v.%curver%"
set AS=Achilles
set "ifdef=if defined"
set "ifNdef=if not defined"
if exist "%windir%\sysnative\cmd.exe" (set "sysdir=%windir%\sysnative\") else (set "sysdir=%windir%\system32\")
if /i "%sysdir%"=="X:\windows\system32\" set "sysdir="
for %%i in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
    if exist "%%i:\Windows\System32" (
        set "sys=%%i"
        goto :SysFound
    )
)
:SysFound
cls
%ifNdef% sys set "sys=C"
%ifNdef% sysdir set "sysdir=%sys%:\windows\system32\"
set "syswow=%sys%:\windows\SysWOW64"
set "cmd=%sysdir%cmd.exe"
set "reg=%sysdir%reg.exe"
set "ra=%reg% add"
set "rq=%reg% query"
set "rd=%reg% delete"
set "rs=%reg% save"
set "rl=%reg% load"
set "ru=%reg% unload"
set "dw=REG_DWORD"
set "sz=REG_SZ"
set "msz=REG_MULTI_SZ"
set "bcdedit=%sysdir%bcdedit.exe"
set "sc=%sysdir%sc.exe"
set "find=%sysdir%find.exe"
if /i "%~1"=="sac" goto :SkipNullCheck
(%sc% query Null | %find% /i "RUNNING")||(%sc% config Null start= system&%sc% start Null)||(cls&echo.&echo "Null" service is not running, run script as administrator manually&echo.&pause&exit)
:SkipNullCheck
cls
echo Achilles' Script...
set "findstr=%sysdir%findstr.exe"
set powershell="%sysdir%WindowsPowerShell\v1.0\powershell.exe"
%ifdef% ProgramFiles(x86) set csc="%windir%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" 
%ifNdef% ProgramFiles(x86) set csc="%windir%\Microsoft.NET\Framework\v4.0.30319\csc.exe" 
set "sp=Set-MpPreference"
set "regsvr32=%sysdir%regsvr32.exe"
set "regsvr=%syswow%\regsvr32.exe"
set "whoami=%sysdir%whoami.exe"
set "fltmc=%sysdir%fltmc.exe"
set "schtasks=%sysdir%schtasks.exe"
set "shutdown=%sysdir%shutdown.exe"
set "timeout=%sysdir%timeout.exe"
set "reagentc=%sysdir%reagentc.exe"
set "tk=%sysdir%taskkill.exe"
set "gpupdate=%sysdir%gpupdate.exe"
set "tasklist=%sysdir%tasklist.exe"
set "mountvol=%sysdir%mountvol.exe"
set "manage-bde=%sysdir%manage-bde.exe"
set "curl=%sysdir%curl.exe"
set "Script=%~dpnx0"
set ScriptPS=\"%~dpnx0\"
set ASR="HKLM\Software\%AS%Script"
set "pth=%~dp0"
%rq% %ASR% /v "Name" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "Name" 2^>nul') do (set "ASN=%%b")
echo [1;30mInitialization...[0m
%ifdef% ASN goto SkipRandom
setlocal EnableDelayedExpansion
set index=8
set number=52
set symbols=abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ
set "name="
set "rand=0"
:loopgen
set /a rand=%number%*%random%/32768
set name=!symbols:~%rand%,1!%name%
set /a index-=1
if %index% GTR 0 goto :loopgen
endlocal & set "ASN=%name%"
:SkipRandom
set "ScriptC=%sys%:\%ASN%.cmd"
%ifdef% save goto :SkipFindSave
%rq% %ASR% /v "Save" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "Save" 2^>nul') do (set "save=%%b"&goto :SkipFindSave)
%ifNdef% save set "save=%pth%"
%ifNdef% usertemp set "usertemp=%temp%"
set SaveDesktop=
if "%pth:~0,2%"=="\\" set SaveDesktop=1
for %%D in ("%temp%" "%tmp%" "%usertemp%") do if not defined SaveDesktop if not "%%~D"=="" call :IsTempPath "%%~D"
%ifdef% SaveDesktop set "save="
%ifdef% SaveDesktop for /f "tokens=2*" %%a in ('%rq% "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v "Desktop" 2^>nul') do set "save=%%b\"
%ifdef% SaveDesktop %ifdef% save call set "save=%save%"
%ifdef% SaveDesktop %ifdef% save set "save=%save:"=%"
%ifdef% SaveDesktop %ifNdef% save set "save=%USERPROFILE%\Desktop\"
%ifdef% SaveDesktop if not exist "%save%" set "save=%USERPROFILE%\Desktop\"
set "save=%save%Achilles Backup\"
:SkipFindSave
echo [1;30mChecking the settings...[0m
if not exist "%temp%" set "temp=%sys%:"
if not "%save:~-1%"=="\" set "save=%save%\"
set "hl=%temp%\hklm.list"
set "hc=%temp%\hkcu.list"
set "mp=%temp%\%ASN%machine.txt"
set "up=%temp%\%ASN%user.txt"
%rq% %ASR% /v "NotDisableSecHealth" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "NotDisableSecHealth" 2^>nul') do (set "NotDisableSecHealth=%%b")
%rq% %ASR% /v "NotHideSystray" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "NotHideSystray" 2^>nul') do (set "NotHideSystray=%%b")
%rq% %ASR% /v "NotDisableWscsvc" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "NotDisableWscsvc" 2^>nul') do (set "NotDisableWscsvc=%%b")
%rq% %ASR% /v "DisableAppLocker" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "DisableAppLocker" 2^>nul') do (set "DisableAppLocker=%%b")
%rq% %ASR% /v "DisableCIPolicies" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "DisableCIPolicies" 2^>nul') do (set "DisableCIPolicies=%%b")
%rq% %ASR% /v "DisablePkcsPolicies" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "DisablePkcsPolicies" 2^>nul') do (set "DisablePkcsPolicies=%%b")
%rq% %ASR% /v "UseReboot2Safe" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "UseReboot2Safe" 2^>nul') do (set "UseReboot2Safe=%%b")
%rq% %ASR% /v "Reboot2Safe4Restore" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "Reboot2Safe4Restore" 2^>nul') do (set "Reboot2Safe4Restore=%%b")
%rq% %ASR% /v "NoReboot4Restore" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "NoReboot4Restore" 2^>nul') do (set "NoReboot4Restore=%%b")
%rq% %ASR% /v "ResetPlatform" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "ResetPlatform" 2^>nul') do (set "ResetPlatform=%%b")
%rq% %ASR% /v "NoReboot" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "NoReboot" 2^>nul') do (set "NoReboot=%%b")
%rq% %ASR% /v "TryBypassTamper" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% %ASR% /v "TryBypassTamper" 2^>nul') do (set "TryBypassTamper=%%b")
set "arg1=%~1"
set "arg2=%~2"
shift
set "args=%*"
set "runasti="
%ifdef% args %ifdef% arg2 set "runasti=%args:* =%"
set "msg=call :2LangMsg"
set "err=call :2LangErr"
set "errn=call :2LangErrNoPause"
set L=ru
set isTrustedInstaller=
set "dl=Disable"
set "el=Enable"
set "df=Defend"
set "wd=Windows %df%er"
set "ss=SmartScreen"
set "cv=CurrentVersion"
set "scc=SYSTEM\CurrentControlSet\Control"
set "smw=SOFTWARE\Microsoft\Windows"
set "spm=SOFTWARE\Policies\Microsoft"
set "smpm=SOFTWARE\Microsoft\PolicyManager\current\device"
set "smwd=%smw% %df%er"
set "smwci=%smw% NT\%cv%\Image File Execution Options"
set "spmwd=%spm%\%wd%"
set "sccd=%scc%\DeviceGuard"
set "scs=SYSTEM\CurrentControlSet\Services"
set "scl=SOFTWARE\Classes"
set "uwpsearch=HKLM\%scl%\Local Settings\%smw%\%cv%\AppModel\PackageRepository\Packages"
set "regback=%save%Registry Backup"
set "plist=HKLM\%smw% NT\%cv%\ProfileList"
set "evt=WINEVT\Channels\Microsoft-Windows-"
set psc=%powershell% -MTA -NoP -NoL -NonI -EP Bypass
set d0=/t %dw% /d 0 /f
set d1=/t %dw% /d 1 /f
set dbg=/v "Debugger" /t %sz% /d "systray.exe" /f
set "pdbg=;Debugger;SZ;systray.exe"
set tiT=/sc ONSTART /ru "NT SERVICE\TrustedInstaller" /rl HIGHEST /f
set "spmp=%spmwd%\Policy Manager"
set "smps=%smpm%\Windows%df%erSecurityCenter"
set "smpd=%smpm%\%df%er"
set "rtp=Real-Time Protection"
set "ecs=%smwd%\Features\EcsConfigs"
set "evc=%smw%\%cv%\%evt%"
set "appx=%smw%\%cv%\Appx\AppxAllUserStore"
set "wsc=%spmwd% Security Center"
set "ntf=%smw%\%cv%\Notifications\Settings\Windows.SystemToast.SecurityAndMaintenance"
set "att=%smw%\%cv%\Policies\Attachments"
set "ah=%smw%\%cv%\AppHost"
set "hvci=%sccd%\Scenarios\HypervisorEnforcedCodeIntegrity"
set "wdeg=%smwd%\%wd% Exploit Guard"
set "spweg=%spmwd%\%wd% Exploit Guard"
set "wtds=%smw%\%cv%\WTDS"
set "shs=%smw% Security Health\State"
set "pfwd=%sys%:\Program Files\%wd%"
set "pdwd=%ProgramData%\Microsoft\%wd%\Platform"
(%rq% "HKCU\Keyboard Layout\Preload" 2>nul|%find% "00000419">nul 2>&1) && (set Lang=%L%)
(%rq% "HKCU\Control Panel\Desktop" /v PreferredUILanguages 2>nul|%find% "%L%-%L%">nul 2>&1) && (set Lang=%L%)
::set Lang=
title %AS%'Script
%ifdef% temp call :CheckTemp "%temp%"
%ifdef% tmp call :CheckTemp "%tmp%"
%msg% "[1;30mPrivileges check...[0m" "[1;30mПроверка привилегий...[0m"
%fltmc% >nul 2>&1||(%whoami% /groups|%find% "S-1-5-32-544" >nul 2>&1)||(%ifdef% Lang (echo Запустите этот файл из-под учетной записи с правами администратора&pause&exit) else (echo Run this file under an account with administrator privileges&pause&exit))
if not "%arg1%"=="sac" if not exist %powershell% %err% "Error %powershell% file does not exist" "Ошибка файл %powershell% не найден"
call :CheckTrusted||%bcdedit% >nul 2>&1||goto :NeedAdmin
goto :AdminOK
:NeedAdmin
if "%AdminRestart%"=="1" (%err% "Error! bcdedit is broken or unable to get admin rights using powershell" "Ошибка! bcdedit поломан или невозможно получить права администратора через powershell"&exit)
%msg% "Requesting Administrator privileges..." "Запрос привилегий администратора..."
%psc% -c "$q=[char]34;$a='/c set AdminRestart=1&'+$q+$env:Script+$q;if($env:args){$a+=' '+$env:args};Start-Process $env:cmd -ArgumentList $a -Verb RunAs"
exit
:AdminOK
if /i not "%arg1%"=="sac" (
	echo test>>"%pth%test.ps1"&&del /f /q "%pth%test.ps1"||(%err% "Write test failed in %pth%test.ps1" "Ошибка тестовой записи в %pth%test.ps1")
	echo test>>"%pth%test.cmd"&&del /f /q "%pth%test.cmd"||(%err% "Write test failed in %pth%test.cmd" "Ошибка тестовой записи в %pth%test.cmd")
)
set REBOOT_PENDING=
%rq% "HKLM\%smw%\%cv%\WindowsUpdate\Auto Update\RebootRequired" > nul 2>&1 && set REBOOT_PENDING=1
%rq% "HKLM\%smw%\%cv%\Component Based Servicing\RebootPending" > nul 2>&1 && set REBOOT_PENDING=1
%ifNdef% NoPending %ifNdef% SAFEBOOT_OPTION %ifNdef% SecondStage %ifdef% arg1 %ifdef% REBOOT_PENDING %errn% "Scheduled actions during reboot, reboot before using the script" "Запланированы действия во время перезагрузки, перед использованием скрипта перезагрузитесь"
%msg% "[1;30mDetermining the Windows version...[0m" "[1;30mОпределение версии Windows...[0m"
for /f "tokens=4 delims= " %%v in ('ver') do set "win=%%v"
for /f "tokens=3 delims=." %%v in ('echo  %win%') do set /a "build=%%v"
for /f "tokens=1 delims=." %%v in ('echo  %win%') do set /a "win=%%v"
for /f "tokens=4" %%a in ('ver') do set "WindowsBuild=%%a"
set "WindowsBuild=%WindowsBuild:~5,-1%"
for /f "tokens=2*" %%a in ('%rq% "HKLM\%smw% NT\%cv%" /v ProductName') do set "WindowsVersion=%%b"
for /f %%A in ("%build%") do if %%A geq 22000 set WindowsVersion=%WindowsVersion:10=11%
%ifNdef% arg1 for /f %%A in ("%win%") do if %%A lss 10 (%ifdef% Lang (echo Этот скрипт разработан для Windows 10 и новее&echo.&pause&exit) else (echo This Script is designed for Windows 10 and later&echo.&pause&exit))
%msg% "[1;30mChecking arguments...[0m" "[1;30mПроверка аргументов...[0m"
%ifdef% arg1 (
	for %%i in (apply multi restore block unblock ti backup safeboot winre sac uwpoff uwpon fixboot tpoff) do if "%arg1%"=="%%i" set "isValidArg=%%i"
	%ifNdef% isValidArg %errn% "Invalid command line arguments %args%" "Недопустимые аргументы командной строки %args%"
	set isValidArg=
)
%rd% %ASR% /f >nul 2>&1
%ifNdef% arg1 if exist "%temp%\hkcu.txt" del /f /q "%temp%\hkcu.txt">nul 2>&1
if "%arg1%"=="apply" (
	%ifdef% arg2 for %%i in (1 2 3 4 5 policies setting services block) do if "%arg2%"=="%%i" set "isValidArg=%%i"
	%ifNdef% isValidArg %errn% "Invalid command line arguments %args%" "Недопустимые аргументы командной строки %args%"
	%ifdef% arg2 for %%i in (1 2 3 4 5) do if "%arg2%"=="%%i" call :Menu%%i
	if "%arg2%"=="policies" set Policies=1
	if "%arg2%"=="setting"  set Registry=1
	if "%arg2%"=="services" set Services=1
	if "%arg2%"=="block"    set Block=1
	call :MAIN
)
if "%arg1%" neq "multi" goto :SkipMulti
	:multi
	set "multi=%~1"
	set isValidArg=
	%ifdef% multi for %%i in (policies setting services block) do if "%multi%"=="%%i" set "isValidArg=%%i"
	%ifNdef% isValidArg %errn% "Invalid command line arguments %args%" "Недопустимые аргументы командной строки %args%"
	if "%isValidArg%"=="policies" set Policies=1
	if "%isValidArg%"=="setting"  set Registry=1
	if "%isValidArg%"=="services" set Services=1
	if "%isValidArg%"=="block"    set Block=1
	shift
    if "%~1"=="" (call :MAIN & goto :SkipMulti)
    goto :multi
:SkipMulti
if "%arg1%"=="restore" call :Menu5
if "%arg1%"=="block"   %ifdef% arg2 (call :BlockProcess "%arg2%"&exit /b)
if "%arg1%"=="unblock" %ifdef% arg2 (call :UnBlockProcess "%arg2%"&exit /b)
if "%arg1%"=="ti"      %ifdef% arg2 (call :TrustedRun&exit /b)
if "%arg1%"=="backup"  (
	set NoBackup=
	del /f /q "%save%MySecurityDefaults.reg">nul 2>&1
	rd /s /q "%regback%">nul 2>&1
	call :LoadUsers
	call :Backup
	call :UnloadUsers
	exit /b
)
if "%arg1%"=="safeboot" call :Reboot2Safe only
if "%arg1%"=="winre"  call :WinRE&exit /b
if "%arg1%"=="sac"    call :SAC&exit /b
if "%arg1%"=="uwpoff" %ifdef% arg2 (call :BlockUWP "%arg2%"&exit /b)
if "%arg1%"=="uwpon"  %ifdef% arg2 (call :UnBlockUWP "%arg2%"&exit /b)
if "%arg1%"=="fixboot" %psc% -c "$cur = $null; if ((bcdedit /enum '{current}' /v | Out-String) -match '\{[a-f0-9-]+\}') { $cur = $Matches[0] }; ((bcdedit /v | Out-String) -split '\r?\n\r?\n' | Where-Object { $_ -match '(?m)^description\s+Safe Mode\s*$' } | ForEach-Object { ([regex]::Match($_, '\{[a-f0-9-]+\}')).Value }) | Where-Object { $_ -and $_ -ne $cur } | ForEach-Object { bcdedit /delete $_ /f >$null 2>&1 }"&%bcdedit% /timeout 30&%bcdedit% /deletevalue {bootmgr} displaybootmenu&exit /b
if "%arg1%"=="tpoff"  cls&call :TpOff&exit /b
if "%arg1%" neq "" %errn% "Invalid command line arguments %args%" "Недопустимые аргументы командной строки %args%"

::##############################################################
:BEGIN
set Item=
set Policies=
set Registry=
set Services=
set Block=

call :Screen
%ifNdef% Lang (choice /C 1234567890X /N /M "Enter menu item number using your keyboard:") else (choice /C 1234567890X /N /M "Введите номер пункта меню используя клавиатуру:")
set "Item=%errorlevel%"
if %Item% lss 1 goto :BEGIN
if %Item% gtr 10 exit
if %Item%==4 %ifNdef% ViewBlock goto :BEGIN
call :Menu%Item%
goto :BEGIN

:Menu10
call :Status
exit /b

:Menu4
set Block=1
:Menu3
set Services=1
:Menu2
set Registry=1
:Menu1
set Policies=1
goto :MAIN

:Menu5
cls
%ifNdef% SAFEBOOT_OPTION %ifNdef% NoPending %ifNdef% SecondStage %ifdef% REBOOT_PENDING %err% "Scheduled actions during reboot, reboot before using the script" "Запланированы действия во время перезагрузки, перед использованием скрипта перезагрузитесь"
%ifNdef% arg1 %ifNdef% NoWarn (call :WarnRestore || exit /b)
%msg% "Restore defaults..." "Восстановление по умолчанию..."
%ifdef% Item set "args=apply %Item%"
%ifNdef% SecondStage call :LoadUsers
%ifNdef% SecondStage call :RestoreCurrentUser
%ifNdef% SAFEBOOT_OPTION %ifdef% Reboot2Safe4Restore call :Reboot2Safe
call :CheckTrusted||%ifNdef% TiTried (call :SaveState&set "SecondStage=1"&set "TiTried=1"&call :TrustedRun 1&&exit&set "SecondStage="&set "TiTried=")
call :Restore
for /f %%A in ("%build%") do if %%A geq 22000 %ra% "HKLM\%smw%\%cv%\RunOnce" /v "RevertPlatform" /t %sz% /d "\"%pfwd%\MpCmdRun.exe\" -RevertPlatform" /f>nul 2>&1
%rd% %ASR% /f >nul 2>&1
call :UnloadUsers
%ifdef% SAFEBOOT_OPTION call :Reboot2Normal
%ifNdef% NoReboot4Restore call :Reboot2Normal
%msg% "DONE" "ЗАВЕРШЕНО"
%timeout% /t 3
exit

:Menu6
set SubItem=
call :Header
%msg% " [36m───────────────────────────────────────────────────────────────────────────── [0m" " [36m────────────────────────────────────────────────────────────────────────────── [0m"
%msg% " [1;32mSystem analysis... [0m" " [1;32mАнализ системы... [0m"
echo.
del /f /q "%temp%\%AS%status.txt">nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "Write-Host HypervisorPresent $((Get-CimInstance -ClassName Win32_ComputerSystem).HypervisorPresent);$dg=Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard;if($dg){Write-Host VBSStatus $dg.VirtualizationBasedSecurityStatus;Write-Host VBSServices (','+($dg.SecurityServicesRunning -join ',')+ ',')}">"%temp%\%AS%status.txt" 2>&1
chcp 65001 >nul 2>&1
call :CheckGuardStatus
del /f /q "%temp%\%AS%status.txt">nul 2>&1
cls
call :Header
%msg% " [36m───────────────────────────────────────────────────────────────────────────── [0m" " [36m────────────────────────────────────────────────────────────────────────────── [0m"
%ifdef% DefLsaLock (%msg% " LSA               [31mLocked [0m" " LSA               [31mЗаблокирован [0m") else (%ifdef% DefLsa (%msg% " LSA               [1;32mNOT [0mlocked   [31m[ON] [0m" " LSA               [1;32mНЕ [0mзаблокирован   [31m[ON] [0m") else (%msg% " LSA               [1;32mNOT [0mlocked" " LSA               [1;32mНЕ [0mзаблокирован"))
%ifdef% DefVBSLock (%msg% " VBS               [31mLocked [0m" " VBS               [31mЗаблокирован [0m") else (%ifdef% DefVBS (%ifNdef% DefVBSreg (%ifdef% hyperv (%msg% " VBS               [1;32mNOT [0mlocked   [36m[ON] [0m  [1;35m[HyperV] [0m" " VBS               [1;32mНЕ [0mзаблокирован   [36m[ON] [0m  [1;35m[HyperV] [0m") else (%msg% " VBS               [1;32mNOT [0mlocked   [31m[ON] [0m" " VBS               [1;32mНЕ [0mзаблокирован   [31m[ON] [0m")) else (%msg% " VBS               [1;32mNOT [0mlocked   [31m[ON] [0m" " VBS               [1;32mНЕ [0mзаблокирован   [31m[ON] [0m")) else (%msg% " VBS               [1;32mNOT [0mlocked" " VBS               [1;32mНЕ [0mзаблокирован"))
%ifdef% DefCredLock (%msg% " Credential Guard  [31mLocked [0m" " Credential Guard  [31mЗаблокирован [0m") else (%ifdef% DefCred (%msg% " Credential Guard  [1;32mNOT [0mlocked   [31m[ON] [0m" " Credential Guard  [1;32mНЕ [0mзаблокирован   [31m[ON] [0m") else (%msg% " Credential Guard  [1;32mNOT [0mlocked" " Credential Guard  [1;32mНЕ [0mзаблокирован"))
%ifdef% hypervbcd (%ifdef% hypervrun (%msg% " Hypervisor        [31mEnabled [0m   [31m[Active] [0m" " Hypervisor        [31mВключён [0m   [31m[Активен] [0m") else (%msg% " Hypervisor        [31mEnabled [0m   [1;30m[Inactive] [0m" " Hypervisor        [31mВключён [0m   [1;30m[Не активен] [0m")) else (%ifdef% hypervrun (%msg% " Hypervisor        [1;32mDisabled [0m   [1;35m[Active] [0m" " Hypervisor        [1;32mВыключен [0m   [1;35m[Активен] [0m") else (%ifdef% hypervfeat (%msg% " Hypervisor        [1;32mDisabled [0m   [1;35m[HyperV] [0m" " Hypervisor        [1;32mВыключен [0m   [1;35m[HyperV] [0m") else (%msg% " Hypervisor        [1;32mDisabled [0m" " Hypervisor        [1;32mВыключен [0m")))
%msg% "[36m────────────────────────────────────────────────────────────────────────────┐[0m" "[36m─────────────────────────────────────────────────────────────────────────────┐[0m"
%msg% " [1;34m[1][0m Unlock LSA [1;30m[Local Security Authority protection][0m                       [36m│[0m" " [1;34m[1][0m Разблокировать LSA [1;30m[Защита локальной системы безопасности][0m              [36m│[0m"
%msg% " [1;34m[2][0m Unlock VBS [1;30m[Virtualization based security][0m                             [36m│[0m" " [1;34m[2][0m Разблокировать VBS [1;30m[Безопасность на основе виртуализации][0m               [36m│[0m"
%msg% " [1;34m[3][0m Unlock Credential Guard                                                [36m│[0m" " [1;34m[3][0m Разблокировать Credential Guard                                         [36m│[0m"
%msg% " [1;34m[4][0m Unlock All                                                             [36m│[0m" " [1;34m[4][0m Разблокировать всё                                                      [36m│[0m"
%msg% " [1;34m[5][0m Disable Hypervisor and reboot                                          [36m│[0m" " [1;34m[5][0m Отключить гипервизор и перезагрузиться                                  [36m│[0m"
%msg% " [1;34m[6][0m Disable Hypervisor and unlock all                                      [36m│[0m" " [1;34m[6][0m Отключить гипервизор и разблокировать всё                               [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [1;35m[X][0m Back                                                                   [36m│[0m" " [1;35m[X][0m Назад                                                                   [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┘[0m" "[36m─────────────────────────────────────────────────────────────────────────────┘[0m"
%ifNdef% Lang (choice /C 123456X /N /M "Enter menu item number using your keyboard:") else (choice /C 123456X /N /M "Введите номер пункта меню используя клавиатуру:")
set "SubItem=%errorlevel%"
if [%SubItem%] == [1] (call :UnlockUEFI LSA&goto :Menu6)
if [%SubItem%] == [2] (call :UnlockUEFI VBS&goto :Menu6)
if [%SubItem%] == [3] (call :UnlockUEFI CG&goto :Menu6)
if [%SubItem%] == [4] (call :UnlockUEFI ALL&goto :Menu6)
if [%SubItem%] == [5] (
	%bcdedit% /set hypervisorlaunchtype off >nul 2>&1 && (
		%manage-bde% -protectors %sys%: -%dl% -rebootcount 1 >nul 2>&1
		call :Reboot2Normal
		exit
	) || (
		cls
		%msg% "Failed to disable Hypervisor in BCD" "Не удалось отключить гипервизор в BCD"
		echo.
		pause
		goto :Menu6
	)
)
if [%SubItem%] == [6] (call :UnlockUEFI ALLHV&goto :Menu6)
exit /b
 
:Menu7
set SubItem=
call :Header
%msg% "[36m────────────────────────────────────────────────────────────────────────────┐[0m" "[36m─────────────────────────────────────────────────────────────────────────────┐[0m"
%msg% " [1;34m[1][0m Reboot to UEFI                                                         [36m│[0m" " [1;34m[1][0m Перезагрузиться в UEFI                                                  [36m│[0m"
%msg% " [1;34m[2][0m Reboot to Windows Recovery Environment                                 [36m│[0m" " [1;34m[2][0m Перезагрузиться в среду восстановления Windows                          [36m│[0m"
%msg% " [1;34m[3][0m Reboot to Safe mode                                                    [36m│[0m" " [1;34m[3][0m Перезагрузиться в безопасный режим                                      [36m│[0m"
%msg% " [1;34m[4][0m Reboot normal                                                          [36m│[0m" " [1;34m[4][0m Перезагрузиться обычно                                                  [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [1;35m[X][0m Back                                                                   [36m│[0m" " [1;35m[X][0m Назад                                                                   [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┘[0m" "[36m─────────────────────────────────────────────────────────────────────────────┘[0m"
%ifNdef% Lang (choice /C 1234X /N /M "Enter menu item number using your keyboard:") else (choice /C 1234X /N /M "Введите номер пункта меню используя клавиатуру:")
set "SubItem=%errorlevel%"
if [%SubItem%] == [1] (
	%ifNdef% SAFEBOOT_OPTION (
		%shutdown% /r /fw /t 3 /c "Reboot to UEFI" >nul 2>&1 && (%timeout% /t 4&exit) || (cls&%msg% "Unable to reboot into UEFI" "Невозможно перезагрузиться в UEFI"&echo.&pause&goto :Menu7)
	) else (
		cls&%msg% "You cannot reboot into UEFI from Safe Mode" "Нельзя перезагрузиться в UEFI из безопасного режима"&echo.&pause&goto :Menu7
	)
)
if [%SubItem%] == [2] (cls&(call :WinRE || goto :Menu7)&exit)
if [%SubItem%] == [3] (cls&call :Reboot2Safe only)
if [%SubItem%] == [4] (%shutdown% /r /f /t 3 /c "Reboot"&%timeout% /t 4&exit)
exit /b

:Menu8
set SubItem=
call :Header
%msg% "[36m────────────────────────────────────────────────────────────────────────────┐[0m" "[36m─────────────────────────────────────────────────────────────────────────────┐[0m"
%msg% " [36mRun with TrustedInstaller privileges:[0m                                      [36m│[0m" " [36mЗапустить с правами TrustedInstaller:[0m                                       [36m│[0m"
%msg% " [1;34m[1][0m cmd.exe                                                                [36m│[0m" " [1;34m[1][0m cmd.exe                                                                 [36m│[0m"
%msg% " [1;34m[2][0m powershell.exe                                                         [36m│[0m" " [1;34m[2][0m powershell.exe                                                          [36m│[0m"
%msg% " [1;34m[3][0m regedit.exe                                                            [36m│[0m" " [1;34m[3][0m regedit.exe                                                             [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [1;35m[X][0m Back                                                                   [36m│[0m" " [1;35m[X][0m Назад                                                                   [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┘[0m" "[36m─────────────────────────────────────────────────────────────────────────────┘[0m"
%ifNdef% Lang (choice /C 123X /N /M "Enter menu item number using your keyboard:") else (choice /C 123X /N /M "Введите номер пункта меню используя клавиатуру:")
set "SubItem=%errorlevel%"
if [%SubItem%] == [1] (call :TrustedRun 2&goto :Menu8)
if [%SubItem%] == [2] (call :TrustedRun 3&goto :Menu8)
if [%SubItem%] == [3] (call :TrustedRun 4&goto :Menu8)
if %SubItem% gtr 3 exit /b
goto :Menu8

:Menu9
del /f /q "%~dp0latest.json" >nul 2>&1
del /f /q "%~dp0script.tmp"  >nul 2>&1
set SubItem=
call :Header
%msg% "[36m────────────────────────────────────────────────────────────────────────────┐[0m" "[36m─────────────────────────────────────────────────────────────────────────────┐[0m"
%msg% " [1;34m[1][0m Update Script                                                          [36m│[0m" " [1;34m[1][0m Обновить скрипт                                                         [36m│[0m"
%msg% " [1;34m[2][0m Open readme.md online                                                  [36m│[0m" " [1;34m[2][0m Открыть readme.md online                                                [36m│[0m"
%msg% " [1;34m[3][0m Short Help                                                             [36m│[0m" " [1;34m[3][0m Краткая справка                                                         [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [1;35m[X][0m Back                                                                   [36m│[0m" " [1;35m[X][0m Назад                                                                   [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┘[0m" "[36m─────────────────────────────────────────────────────────────────────────────┘[0m"
%ifNdef% Lang (choice /C 123X /N /M "Enter menu item number using your keyboard:") else (choice /C 123X /N /M "Введите номер пункта меню используя клавиатуру:")
set "SubItem=%errorlevel%"
if [%SubItem%] == [1] call :Update
if [%SubItem%] == [2] call :Url
if [%SubItem%] == [3] call :MiniHelp
if %SubItem% gtr 3 exit /b
goto :Menu9

:MAIN
cls
set PoliciesOnly=
%ifdef% Policies %ifNdef% Registry %ifNdef% Services %ifNdef% Block set PoliciesOnly=1
%ifdef% arg1 %ifdef% SecondStage goto :SecondStage
%ifdef% arg1 %ifdef% SAFEBOOT_OPTION goto :MainWork
%ifNdef% SAFEBOOT_OPTION %ifNdef% NoPending %ifNdef% SecondStage %ifdef% REBOOT_PENDING %err% "Scheduled actions during reboot, reboot before using the script" "Запланированы действия во время перезагрузки, перед использованием скрипта перезагрузитесь"
set "DefTamper="
(%rq% "HKLM\%smwd%\Features" /v "TamperProtection">nul 2>&1)&&((%rq% "HKLM\%smwd%\Features" /v "TamperProtection" 2>nul|%find% "0x4">nul 2>&1)&&set "DefTamper="||set DefTamper=1)||set "DefTamper="
%ifdef% DefTamper %ifNdef% TryBypassTamper %ifNdef% UseReboot2Safe (set "UseReboot2Safe=1"&set "AutoReboot2Safe=1")
%ifNdef% NoWarn %ifNdef% arg1 (call :Warning & if errorlevel 2 (goto :MAIN) else if errorlevel 1 (exit /b))
call :LoadUsers
%ifNdef% NoBackup call :Backup
%ifdef% Item set "args=apply %Item%">nul 2>&1
%ifNdef% SAFEBOOT_OPTION (
	call :StopTelemetry
	%ifdef% Registry call :TasksDisable
	%ifNdef% PoliciesOnly %ifNdef% NotCreateReDisablingTasks (%ifdef% Registry (call :TasksForReDisabling) else (%ifdef% Services call :TasksForReDisabling))
	%ifdef% UseReboot2Safe call :Reboot2Safe
	)
:MainWork
%ifdef% SAFEBOOT_OPTION call :LoadUsers
call :WorkUsers
call :CheckTrusted||%ifNdef% TiTried (call :SaveState&set "SecondStage=1"&set "TiTried=1"&call :TrustedRun 1&&exit&set "SecondStage="&set "TiTried="&cls)
:SecondStage
%ifdef% Policies call :Policies
%ifNdef% SAFEBOOT_OPTION call :SetMpPreference
%ifNdef% PoliciesOnly call :ResetPlatform
%ifNdef% SAFEBOOT_OPTION %ifNdef% PoliciesOnly call :StopInstances
%ifdef% Policies call :PoliciesReg
%ifNdef% SAFEBOOT_OPTION (%ifNdef% UseReboot2Safe if exist "%gpupdate%" (%msg% "Updating policy..." "Обновление политик..."&("%gpupdate%" /force>nul 2>&1||"%gpupdate%" /force>nul 2>&1))) else (if exist "%gpupdate%" %ra% "HKLM\%smw%\%cv%\RunOnce" /v "gpupdate" /t %sz% /d "%gpupdate% /force" /f>nul 2>&1)
%ifdef% Registry call :UnregDll
%ifdef% Registry call :ASRdel
%ifdef% Registry call :Registry
%ifdef% DisableCIPolicies %ifdef% Registry call :CIPolicies
%ifdef% Services call :Services
%ifdef%    Block call :Block
%ifNdef% Services (%rq% "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off">nul 2>&1&&(%reg% copy "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" "HKLM\%scc%\SafeBoot\Minimal\Win%df%" /s /f>nul 2>&1&%rd% "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" /f>nul 2>&1))
call :UnloadUsers
%ifdef% SAFEBOOT_OPTION %ifdef% UseReboot2Safe call :Reboot2Normal
%ifNdef% NoReboot call :Reboot2Normal
%ifdef% NoReboot %ra% "HKLM\%smw%\%cv%\RunOnce" /v "NeedRestart" /t %sz% /d "" /f>nul 2>&1
%rd% %ASR% /f >nul 2>&1
%msg% "DONE" "ЗАВЕРШЕНО"
echo.
set arg1=
set Item=
%timeout% /t 3
exit

:2LangMsg
chcp 65001 >nul 2>&1
%ifdef% Lang (echo %~2) else (echo %~1)
%ifdef% SAFEBOOT_OPTION %ifdef% arg1 (%ifdef% Lang (echo %~2>>"%sys%:\%AS%.log") else (echo %~1>>"%sys%:\%AS%.log"))
exit /b

:2LangErr
chcp 65001 >nul 2>&1
(%ifdef% Lang (echo %~2) else (echo %~1))&pause>nul 2>&1&exit

:2LangErrNoPause
chcp 65001 >nul 2>&1
(%ifdef% Lang (echo %~2) else (echo %~1))&exit 1

:CheckTrusted
%whoami% /GROUPS|%find% "S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464">nul 2>&1&&exit /b 0||exit /b 1

:CheckTemp
set "_t=%~1"
%ifNdef% _t exit /b
if not exist "%_t%\." exit /b
if "%_t:~-1%"=="\" set "_t=%_t:~0,-1%"
set "_p=%pth%"
if "%_p:~-1%"=="\" set "_p=%_p:~0,-1%"
if not "%_t:~-1%"==":" (call set "_chk=%%_p:%_t%\=%%") else (set "_chk=%_p%")
if /i not "%_chk%"=="%_p%" if /i not "%_p%"=="%_t%" %err% "The script is running from an archive or a subfolder in temp. Run the script from another location." "Скрипт запущен из архива или подпапки в темпе. Запустите скрипт из другого места."
for %%I in ("%_t%\.") do set "_ts=%%~sI"
for %%I in ("%_p%\.") do set "_ps=%%~sI"
if "%_ts:~-1%"=="\" set "_ts=%_ts:~0,-1%"
if "%_ps:~-1%"=="\" set "_ps=%_ps:~0,-1%"
if not "%_ts:~-1%"==":" (call set "_chk=%%_ps:%_ts%\=%%") else (set "_chk=%_ps%")
if /i not "%_chk%"=="%_ps%" if /i not "%_ps%"=="%_ts%" %err% "The script is running from an archive or a subfolder in temp. Run the script from another location." "Скрипт запущен из архива или подпапки в темпе. Запустите скрипт из другого места."
set "_t="&set "_p="&set "_ts="&set "_ps="&set "_chk="
exit /b

:IsTempPath
set "_t=%~1"
%ifNdef% _t exit /b
if "%_t:~-1%"=="\" set "_t=%_t:~0,-1%"
set "_p=%pth%"
if "%_p:~-1%"=="\" set "_p=%_p:~0,-1%"
if /i "%_p%"=="%_t%" (set "SaveDesktop=1"&goto :EndIsTempPath)
if not "%_t:~-1%"==":" (call set "_chk=%%_p:%_t%\=%%") else (set "_chk=%_p%")
if /i not "%_chk%"=="%_p%" (set "SaveDesktop=1"&goto :EndIsTempPath)
if not exist "%_t%\." goto :EndIsTempPath
for %%I in ("%_t%\.") do set "_ts=%%~sI"
for %%I in ("%_p%\.") do set "_ps=%%~sI"
if "%_ts:~-1%"=="\" set "_ts=%_ts:~0,-1%"
if "%_ps:~-1%"=="\" set "_ps=%_ps:~0,-1%"
if /i "%_ps%"=="%_ts%" (set "SaveDesktop=1"&goto :EndIsTempPath)
if not "%_ts:~-1%"==":" (call set "_chk=%%_ps:%_ts%\=%%") else (set "_chk=%_ps%")
if /i not "%_chk%"=="%_ps%" set "SaveDesktop=1"
:EndIsTempPath
set "_t="&set "_p="&set "_ts="&set "_ps="&set "_chk="
exit /b

:Warning
cls
set SubItem=
if "%Item%"=="1" %msg% " [4;1;32mGroup Policies                                                                  [0m" " [4;1;32mГрупповые политики                                                              [0m"
if "%Item%"=="2" %msg% " [4;1;32mGroup Policies + Registry Settings                                              [0m" " [4;1;32mГрупповые политики + Настройки реестра                                          [0m"
if "%Item%"=="3" %msg% " [4;1;32mGroup Policies + Registry Settings + Disabling Services and drivers             [0m" " [4;1;32mГрупповые политики + Настройки реестра + Отключение служб и драйверов           [0m"
if "%Item%"=="4" %msg% " [4;1;32mPolicies + Settings + Disabling Services and drivers + Block launch             [0m" " [4;1;32mПолитики + Настройки + Отключение служб и драйверов + Блокировка запуска        [0m"
if exist "%save%MySecurityDefaults.reg" %msg% " [1;30mMySecurityDefaults.reg is detected, backup of the current settings will be skipped.[0m" " [1;30mОбнаружен MySecurityDefaults.reg, будет пропущен бэкап текущих настроек.[0m"
if exist "%save%MySecurityDefaults.reg" echo  "%save%MySecurityDefaults.reg"
%ifdef% Policies (
%msg% " [36mGroup policies will be applied to %dl%:[0m" " [36mБудут применены групповые политики для отключения компонент:[0m"
%msg% " Microsoft %df%er, Tamper protection, Smart App Control," " Microsoft %df%er, Защита от подделки, Интеллектуальное управление приложениями,"
%msg% " Virtual based security, Local Security Authority protection, Credential Guard." " Безопасность на основе виртуализации VBS, Защита LSA, Credential Guard."
%msg% " %ss%, Attack surface reduction ASR rules." " %ss%, Правила сокращения направлений атак ASR."
if exist "%sysdir%MRT.exe" %msg% " %dl% updating and reporting for Malicious Software Removal Tool." " Отключено обновление и отчеты средства удаления вредоносных программ MRT."
)
%ifdef% Registry (
%msg% " [36mWill be disabled:[0m" " [36mБудут отключены:[0m"
%msg% " Tasks in scheduler, warnings for downloaded files, file explorer extensions." " Задачи планировщика, предупреждения для скачанных файлов, расширения проводника."
)
%ifdef% Services (%ifdef% DisableAppLocker (%msg% " %df%er services and drivers. Applocker." " Службы и драйверы защитника. Applocker.") else (%msg% " %df%er services and drivers." " Службы и драйверы защитника."))
%ifdef%    Block %msg% " Launch of %df%er executable files and services will be blocked." " Будет заблокирован запуск исполняемых файлов и служб защитника."
%ifdef% Registry (%ifdef% DisableCIPolicies (%msg% " Code integrity policies and app control." " Политики целостности кода и управления приложениями.") else (echo.)) else (echo.) 
%ifNdef% NotDisableSecHealth (%msg% " Security application and its components." " Приложение Безопасность и его компоненты.") else (echo.)
%msg% " [1;30mUse the numbers on your keyboard to change settings, continue, or cancel.[0m" " [1;30mИспользуйте цифры на клавиатуре для изменения настроек, продолжения или отмены.[0m"
%msg% " [36mSetting:[0m" " [36mНастройки:[0m"
if exist "%save%MySecurityDefaults.reg" (%msg% " [1;30m[2] Backup                                      [ ][0m" " [1;30m[2] Резервная копия                                     [ ][0m") else (
%ifNdef% NoBackup (%msg% " [[33m2[0m] Backup                                      [[32mV[0m]" " [[33m2[0m] Резервная копия                                     [[32mV[0m]") else (%msg% " [[33m2[0m] Backup                                      [[31mX[0m]" " [[33m2[0m] Резервная копия                                     [[31mX[0m]")
)
%ifNdef% NotDisableSecHealth (%msg% " [[33m3[0m] %dl% Security application                [[32mV[0m]" " [[33m3[0m] Отключить приложение Безопасность                   [[32mV[0m]") else (%msg% " [[33m3[0m] %dl% Security application                [[31mX[0m]"  " [[33m3[0m] Отключить приложение Безопасность                   [[31mX[0m]")
%ifNdef% NotDisableSecHealth (echo  [1;30m[4] -[0m) else (
%ifNdef% NotHideSystray (%msg% " [[33m4[0m] %dl% Security app tray icon              [[32mV[0m]" " [[33m4[0m] Отключить иконку в трее приложения Безопасность     [[32mV[0m]") else (%msg% " [[33m4[0m] %dl% Security app tray icon              [[31mX[0m]" " [[33m4[0m] Отключить иконку в трее приложения Безопасность     [[31mX[0m]")
)
%ifNdef% Services (echo  [1;30m[5] -[0m) else (%ifdef% NotDisableSecHealth (echo  [1;30m[5] -[0m) else (
	%ifNdef% NotDisableWscsvc (%msg% " [[33m5[0m] %dl% Security center service             [[32mV[0m]" " [[33m5[0m] Отключить службу центра безопасности                [[32mV[0m]") else (%msg% " [[33m5[0m] %dl% Security center service             [[31mX[0m]" " [[33m5[0m] Отключить службу центра безопасности                [[31mX[0m]")
))
set DefTamper=
(%rq% "HKLM\%smwd%\Features" /v "TamperProtection">nul 2>&1)&&((%rq% "HKLM\%smwd%\Features" /v "TamperProtection" 2>nul|%find% "0x4">nul 2>&1)&&set "DefTamper="||set DefTamper=1)||set "DefTamper="
set "DefUI="
(%sc% query DefenderUIService 2>nul|%find% "RUNNING">nul 2>&1)&&set "DefUI=1"
%ifdef% DefTamper (echo  [1;30m[6] -[0m) else (
	%ifdef% UseReboot2Safe (%msg% " [[33m6[0m] Use reboot to Safe Mode                     [[32mV[0m]" " [[33m6[0m] Использовать перезагрузку в безопасный режим        [[32mV[0m]") else (%msg% " [[33m6[0m] Use reboot to Safe Mode                     [[31mX[0m]" " [[33m6[0m] Использовать перезагрузку в безопасный режим        [[31mX[0m]") 
)
%ifdef% DefTamper %ifNdef% TryBypassTamper %ifNdef% UseReboot2Safe (set "UseReboot2Safe=1"&set "AutoReboot2Safe=1")
%ifdef% UseReboot2Safe (echo  [1;30m[7] -[0m) else (
	%ifNdef% NoReboot (%msg% " [[33m7[0m] Reboot after applying all                   [[32mV[0m]" " [[33m7[0m] Перезагрузиться после применения всего              [[32mV[0m]") else (%msg% " [[33m7[0m] Reboot after applying all                   [[31mX[0m]" " [[33m7[0m] Перезагрузиться после применения всего              [[31mX[0m]") 
)
%ifNdef% PoliciesOnly (%ifNdef% NotCreateReDisablingTasks (%msg% " [[33m8[0m] Create tasks for re-disabling after updates [[32mV[0m]" " [[33m8[0m] Создать задания для переотключения после обновлений [[32mV[0m]") else (%msg% " [[33m8[0m] Create tasks for re-disabling after updates [[31mX[0m]" " [[33m8[0m] Создать задания для переотключения после обновлений [[31mX[0m]") )
call :CheckAV||%msg% " [4;1;33mFirst, disable the third-party antivirus manually if it is installed![0m" " [4;1;33mВначале отключите сторонний антивирус вручную, если он установлен![0m"
%ifdef% DefUI %msg% " [4;1;33mDefenderUI (DefenderUIService) is running! Disable DefenderGuard or exit it first![0m" " [4;1;33mЗапущен DefenderUI (DefenderUIService)! Вначале отключите DefenderGuard или закройте его![0m"
%ifdef% DefTamper (%msg% " [33mManually disable Tamper protection in setting[0m" " [33mВручную отключите Защиту от подделки в настройках[0m" 
				   %msg% " [33mfor applying script without restarting into Safe Mode.[0m" " [33mдля применения скрипта без перезагрузки в безопасный режим.[0m" 
				   %msg% " [[33mS[0m] Open Protection setting" " [[33mS[0m] Открыть настройки защиты"
				   %msg% " [[33mD[0m] Disable Tamper protection with automation" " [[33mD[0m] Отключить Защиту от подделки автоматически")
set "DefVBS="&set "DefLsa="&set "DefLsaLock="&set "DefCred="&set "DefCredLock="&set "DefVBSLock="
set /a LockCount=0
(%rq% "HKLM\%hvci%" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBS=1||set DefVBS=
(%rq% "HKLM\%sccd%" /v "%el%VirtualizationBasedSecurity" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBS=1
%ifdef% DefVBS (%rq% "HKLM\%hvci%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSLock=1||set DefVBSLock=
%ifdef% DefVBS (%rq% "HKLM\%sccd%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSLock=1
%ifdef% DefVBSLock %rq% "HKLM\%smw%\%cv%\RunOnce" /v "NeedRestart">nul 2>&1&&set DefVBSLock=
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPLBoot" 2>nul|%find% "0x2">nul 2>&1)&&set DefLsa=1||set DefLsa=
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPL" 2>nul|%find% "0x2">nul 2>&1)&&set DefLsa=1
(%rq% "HKLM\%spm%\Windows\System" /v "RunAsPPL" 2>nul|%find% "0x2">nul 2>&1)&&set DefLsa=1
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPLBoot" 2>nul|%find% "0x1">nul 2>&1)&&set DefLsaLock=1||set DefLsaLock=
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPL" 2>nul|%find% "0x1">nul 2>&1)&&set DefLsaLock=1
(%rq% "HKLM\%spm%\Windows\System" /v "RunAsPPL" 2>nul|%find% "0x1">nul 2>&1)&&set DefLsaLock=1
set DefCred=
set DefCredLock=
(%rq% "HKLM\%sccd%\Scenarios\KeyGuard\Status" /v "CredGuard%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set DefCred=1
%ifdef% DefCred (
	(%rq% "HKLM\%scc%\Lsa" /v "LsaCfgFlags" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
	(%rq% "HKLM\%spm%\Windows\DeviceGuard" /v "LsaCfgFlags" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
	(%rq% "HKLM\%sccd%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
	(%rq% "HKLM\%hvci%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
)
%ifdef% DefLsaLock set /a LockCount+=1
%ifdef% DefVBSLock set /a LockCount+=1 
%ifdef% DefCredLock set /a LockCount+=1
if %LockCount% gtr 0 (%msg% " [31mSome settings are locked in UEFI! Unlock them![0m" " [31mЧасть настроек заблокирована в UEFI! Разблокируйте их![0m" ) else (echo.)
set /a needecho=0
%ifNdef% SAFEBOOT_OPTION %ifdef% UseReboot2Safe (%msg% " [33mThe computer will be restarted [31mtwice[33m, to [31msafe mode[33m and back.[0m" " [33mКомпьютер будет перезагружен [31mдважды[33m, в [31mбезопасный режим[33m и обратно.[0m") else (set /a needecho+=1)
%ifNdef% UseReboot2Safe %ifNdef% NoReboot (%msg% " [33mThe computer will be restarted.[0m" " [33mКомпьютер будет перезагружен.[0m") else (set /a needecho+=1)
if %needecho% gtr 0 echo.
%msg% " [4;1;1mYou really want to %dl% Windows defenses?[0m [[32m1[0m] - [32mYes[0m [[31m0[0m] - [31mNo[0m" " [4;1;1mВы действительно хотите отключить защиты Windows?[0m   [[32m1[0m] - [32mДа[0m [[31m0[0m] - [31mНет[0m"
choice /C 012345678SD /N >nul 2>&1
set "SubItem=%errorlevel%"
																					   if [%SubItem%]==[1] ((%ifdef% AutoReboot2Safe (set "UseReboot2Safe="&set "AutoReboot2Safe="))&exit /b 1)
																					   if [%SubItem%]==[2] (cls&exit /b 0)
if not exist "%save%MySecurityDefaults.reg"                                            if [%SubItem%]==[3] (%ifNdef% NoBackup             (set NoBackup=1)             else (set NoBackup=))
                                                                                       if [%SubItem%]==[4] (%ifNdef% NotDisableSecHealth  (set NotDisableSecHealth=1)  else (set NotDisableSecHealth=))
%ifdef% NotDisableSecHealth                                                            if [%SubItem%]==[5] (%ifNdef% NotHideSystray       (set NotHideSystray=1)       else (set NotHideSystray=))
%ifNdef% NotDisableSecHealth %ifdef% Services                                          if [%SubItem%]==[6] (%ifNdef% NotDisableWscsvc     (set NotDisableWscsvc=1)     else (set NotDisableWscsvc=))
%ifNdef% DefTamper                                                                     if [%SubItem%]==[7] (%ifNdef% UseReboot2Safe       (set UseReboot2Safe=1&set NoReboot=) else (set UseReboot2Safe=))
%ifNdef% UseReboot2Safe 															   if [%SubItem%]==[8] (%ifNdef% NoReboot             (set NoReboot=1)                     else (set NoReboot=))
%ifNdef% PoliciesOnly 																   if [%SubItem%]==[9] (%ifNdef% NotCreateReDisablingTasks     (set NotCreateReDisablingTasks=1)     else (set NotCreateReDisablingTasks=))
%ifdef% DefTamper  																	   if [%SubItem%]==[10] (start "" "windowsdefender://threatsettings"&(%ifdef% AutoReboot2Safe (set "UseReboot2Safe="&set "AutoReboot2Safe="))&exit /b 1)
%ifdef% DefTamper  																	   if [%SubItem%]==[11] (cls&call :TpOff&cls&exit /b 2)
goto :Warning

:WarnRestore
cls
%msg% " [32mRestore Defaults                                                                [0m" " [32mВосстановить по умолчанию                                                [0m"
echo.
%msg% " [36mAll settings and parameters affected by the script will be restored[0m" " [36mБудут восстановлены по умолчанию все настройки и параметры[0m"
%msg% " [36mto their default values.[0m" " [36mзатрагиваемые скриптом.[0m"
echo. 
if exist "%save%MySecurityDefaults.reg" (
%msg% " [1;30mMySecurityDefaults.reg has been detected and will be restored.[0m" " [1;30mОбнаружен MySecurityDefaults.reg, он будет восстановлен.[0m"
%msg% " [1;30mDelete MySecurityDefaults.reg and restart the script,[0m" " [1;30mУдалите MySecurityDefaults.reg и перезапустите скрипт,[0m"
%msg% " [1;30mif you don't want to restore it.[0m" " [1;30mесли не хотите восстанавливать его.[0m"
echo  [1;30m%save%[0m
echo.
)
%msg% " [1;30mUse the numbers on your keyboard to change settings, continue, or cancel.[0m" " [1;30mИспользуйте цифры на клавиатуре для изменения настроек, продолжения или отмены.[0m"
%ifdef% Reboot2Safe4Restore (%msg% " [[33m2[0m] Reboot into Safe Mode for restore* [[32mV[0m]" " [[33m2[0m] Перезагрузиться в безопасный для восстановления* [[32mV[0m]") else (%msg% " [[33m2[0m] Reboot into Safe Mode for restore* [[31mX[0m]" " [[33m2[0m] Перезагрузиться в безопасный для восстановления* [[31mX[0m]")
%ifNdef% Reboot2Safe4Restore (%ifNdef% NoReboot4Restore (%msg% " [[33m3[0m] Reboot after restore [[32mV[0m]" " [[33m3[0m] Перезагрузиться после восстановления  [[32mV[0m]") else (%msg% " [[33m3[0m] Reboot after restore [[31mX[0m]" " [[33m3[0m] Перезагрузиться после восстановления  [[31mX[0m]"))
%msg% " [1;30m*use it if defender services-drivers are active[0m" " [1;30m*используйте если службы-драйверы защитника активны[0m"
echo.
call :CheckAV||%msg% " [1;31mFirst, disable the third-party antivirus manually if it is installed![0m" " [1;31mВначале отключите сторонний антивирус вручную, если он установлен![0m"
%ifNdef% SAFEBOOT_OPTION %ifdef% Reboot2Safe4Restore %msg% " [33mThe computer will be restarted [31mtwice[33m, to [31msafe mode[33m and back.[0m" " [33mКомпьютер будет перезагружен [31mдважды[33m, в [31mбезопасный режим[33m и обратно.[0m"
%ifdef% SAFEBOOT_OPTION %ifdef% Reboot2Safe4Restore %msg% " [33mThe computer will be restarted.[0m" " [33mКомпьютер будет перезагружен.[0m"
echo.
%msg% " [[32m1[0m] - [32mYes[0m [[31m0[0m] - [31mNo[0m" " [[32m1[0m] - [32mДа[0m [[31m0[0m] - [31mНет[0m"
%ifNdef% Lang (choice /C 0123 /N /M "Do you really want to restore the default settings?") else (choice /C 0123 /N /M "Вы действительно хотите восстановить настройки по умолчанию?")
set "SubItem=%errorlevel%"
if [%SubItem%]==[1] exit /b 1
if [%SubItem%]==[2] (cls&exit /b 0)
if [%SubItem%]==[3] (%ifNdef% Reboot2Safe4Restore (set Reboot2Safe4Restore=1) else (set Reboot2Safe4Restore=))
%ifNdef% Reboot2Safe4Restore if [%SubItem%]==[4] (%ifNdef% NoReboot4Restore (set NoReboot4Restore=1) else (set NoReboot4Restore=))
goto :WarnRestore

:Reboot2Safe
%msg% "Preparing to reboot into safe mode..." "Подготовка к перезагрузке в безопасный режим..."
set "only=%~1"
set "BootArgs=%args%"
%ifdef% Item set "BootArgs=apply %Item%"
%tk% /im mmc.exe /t /f>nul 2>&1
set "EventLog="
for /f "tokens=2*" %%a in ('%rq% "HKLM\%scc%\WMI\Autologger\EventLog-System\{555908d1-a6d7-4695-8e1e-26931d2012f4}" /v "%el%d" 2^>nul') do set "EventLog=%%b"
if [%EventLog%]==[0x1] %ra% "HKLM\%scc%\WMI\Autologger\EventLog-System\{555908d1-a6d7-4695-8e1e-26931d2012f4}" /v %el%d %d0%>nul 2>&1
%ifdef% only goto :SkipService
echo using System; using System.Diagnostics; using System.ServiceProcess; namespace %ASN%WindowsService{public class %ASN%Service:ServiceBase{public %ASN%Service(){ServiceName = "0%ASN%"; CanStop = true; AutoLog = false;} protected override void OnStart(string[] args){string %ASN% = @"/c "+'\u0022'+@"%sys%:\%ASN%Boot.cmd"+'\u0022'+" service";Process.Start("cmd.exe", %ASN%); this.Stop();}} class Program {static void Main() {ServiceBase.Run(new %ASN%Service());}}}>"%temp%\%ASN%.cs"
%csc% /out:"%sys%:\%ASN%.exe" "%temp%\%ASN%.cs">nul 2>&1
del /f /q "%temp%\%ASN%.cs">nul 2>&1
%sc% delete 0%ASN%>nul 2>&1
%sc% create 0%ASN% type= own start= auto error= ignore obj= "LocalSystem" binPath= "%sys%:\%ASN%.exe">nul 2>&1
%ra% "HKLM\%scc%\SafeBoot\Minimal\0%ASN%" /ve /t REG_SZ /d "Service" /f>nul 2>&1
:SkipService
call :SafeBoot %only%
%ra% "HKLM\%smw%\%cv%\RunOnce" /v "*%ASN%" /t %sz% /d "cmd.exe /c \"%sys%:\%ASN%Boot.cmd\"" /f>nul 2>&1
%ifNdef% only call :SaveState
%manage-bde% -protectors %sys%: -%dl% -rebootcount 1 >nul 2>&1
%msg% "The computer will now reboot into safe mode." "Компьютер сейчас перезагрузится в безопасный режим."
%ifNdef% Lang (%shutdown% /r /f /t 3 /c "Reboot into safe mode") else (%shutdown% /r /f /t 3 /c "Перезагрузка в безопасный режим")
%timeout% /t 4
exit

:SafeBoot
set "only=%~1"
del /f /q "%sys%:\%ASN%Boot.cmd">nul 2>&1
set boottimeout=30
set displaybootmenu=
set "default="
set "guid="
for /f "tokens=2" %%t in ('%bcdedit% /enum {bootmgr} /v ^| %find% "timeout"') do set "boottimeout=%%t"
for /f "tokens=2" %%t in ('%bcdedit% /enum {bootmgr} /v ^| %find% "displaybootmenu"') do set "displaybootmenu=%%t"
for /f "tokens=2" %%t in ('%bcdedit% /enum {bootmgr} /v ^| %findstr% /b /i "default "') do set "default=%%t"
for /f "tokens=2 delims={}" %%a in ('%bcdedit% /copy {current} /d "Safe Mode" ^| %find% "{"') do set guid=%%a
%ifNdef% guid for /f "tokens=2 delims={}" %%a in ('%bcdedit% /copy {default} /d "Safe Mode" ^| %find% "{"') do set guid=%%a
%ifNdef% guid call :SafeFail
%bcdedit% /timeout "2" >nul 2>&1
%bcdedit% /set {bootmgr} displaybootmenu Yes>nul 2>&1
set asrX=
set asrY=
set asrZ=
%rq% "HKLM\%wdeg%\ASR\Rules" /v "33ddedf1-c6e0-47cb-833e-de6133960387" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% "HKLM\%wdeg%\ASR\Rules" /v "33ddedf1-c6e0-47cb-833e-de6133960387" 2^>nul') do (set "asrX=%%b")
%rq% "HKLM\%spweg%\ASR\Rules" /v "33ddedf1-c6e0-47cb-833e-de6133960387" >nul 2>&1&&for /f "tokens=2*" %%a in ('%rq% "HKLM\%spweg%\ASR\Rules" /v "33ddedf1-c6e0-47cb-833e-de6133960387" 2^>nul') do (set "asrY=%%b")
%ifdef% asrX set "asrX=%asrX:0x=%"
%ifdef% asrY set "asrY=%asrY:0x=%"
(%rq% "HKLM\%spmp%" /v "ASRRules" 2>nul|%find% "33ddedf1-c6e0-47cb-833e-de6133960387=1">nul 2>&1)&&set asrY=1
if "%asrX%"=="1" set asrZ=1
if "%asrY%"=="1" set asrZ=1
%ifNdef% asrZ goto :SkipASRsafe
%msg% "Disabling blocking ASR rule..." "Отключение блокирующего ASR правила..."
call :ApplyPol
echo %spweg%\ASR\Rules;33ddedf1-c6e0-47cb-833e-de6133960387;SZ;^0>"%temp%\%ASN%asr.txt"
echo %wdeg%\ASR\Rules;33ddedf1-c6e0-47cb-833e-de6133960387;SZ;^0>>"%temp%\%ASN%asr.txt"
echo %spmp%;ASRRules;SZ;>>"%temp%\%ASN%asr.txt"
set PolWork=Add&set "PolIn=%temp%\%ASN%asr.txt"&set "PolOut=%sysdir%GroupPolicy\Machine\Registry.pol"
chcp 437 >nul 2>&1&%psc% -f "%PolFile%">nul 2>&1&chcp 65001 >nul 2>&1
"%gpupdate%" /force>nul 2>&1
set PolWork=Del&set "PolIn=%temp%\%ASN%asr.txt"&set "PolOut=%sysdir%GroupPolicy\Machine\Registry.pol"
chcp 437 >nul 2>&1&%psc% -f "%PolFile%">nul 2>&1&chcp 65001 >nul 2>&1
del /f /q "%PolFile%">nul 2>&1
set "PolFile="
del /f /q "%temp%\%ASN%asr.txt">nul 2>&1
if "%asrX%"=="1" (chcp 437 >nul 2>&1&	%psc% -c "%sp% -AttackSurfaceReductionRules_Ids 33ddedf1-c6e0-47cb-833e-de6133960387 -AttackSurfaceReductionRules_Actions Disabled">nul 2>&1&chcp 65001 >nul 2>&1)
%rd% "HKLM\%wdeg%\ASR\Rules" /v "33ddedf1-c6e0-47cb-833e-de6133960387" /f >nul 2>&1
:SkipASRsafe
%bcdedit% /enum {%guid%}|%find% "safeboot">nul 2>&1&&goto :SafeOK||(%bcdedit% /set {%guid%} bootmenupolicy Legacy>nul 2>&1
														%bcdedit% /set {%guid%} hypervisorlaunchtype off>nul 2>&1
														%schtasks% /create /tn "SafebootTemp" /tr "cmd /c bcdedit /set {%guid%} safeboot minimal&bcdedit /default {%guid%}&exit" /sc once /st 00:00 /ru "NT SERVICE\TrustedInstaller" /rl HIGHEST /f>nul 2>&1
														%schtasks% /run /tn "SafebootTemp">nul 2>&1
														%timeout% /T 1 >nul 2>&1
														%schtasks% /delete /tn "SafebootTemp" /f >nul 2>&1)
%bcdedit% /enum {%guid%}|%find% "safeboot">nul 2>&1&&goto :SafeOK||call :BcdService
%bcdedit% /enum {%guid%}|%find% "safeboot">nul 2>&1&&goto :SafeOK||(chcp 437 >nul 2>&1&%powershell% -NoP -EP Bypass -c "Add-Type -AssemblyName System.Windows.Forms; $command = 'bcdedit /set {{}%guid%{}} bootmenupolicy Legacy&bcdedit /set {{}%guid%{}} hypervisorlaunchtype off&bcdedit /set {{}%guid%{}} safeboot minimal&&bcdedit /default {{}%guid%{}}&exit'; $p = Start-Process -FilePath 'cmd.exe' -PassThru -ErrorAction Ignore; if (!$p -or $p.HasExited) { exit }; $i=0; while ($p.MainWindowHandle -eq 0 -and !$p.HasExited -and $i -lt 40) { Start-Sleep -m 50; $p.Refresh(); $i++ }; if ($p.MainWindowHandle -eq 0 -or $p.HasExited) { exit }; $wsh = New-Object -ComObject WScript.Shell; $null = $wsh.AppActivate($p.Id); [System.Windows.Forms.SendKeys]::SendWait($command); [System.Windows.Forms.SendKeys]::SendWait('{ENTER}');  $null = $p.WaitForExit(2000)">nul 2>&1&chcp 65001 >nul 2>&1)
%bcdedit% /enum {%guid%}|%find% "safeboot">nul 2>&1&&goto :SafeOK||%bcdedit% /set {%guid%} safeboot minimal
%bcdedit% /enum {%guid%}|%find% "safeboot">nul 2>&1&&goto :SafeOK||call :SafeFail
:SafeOK
echo ^@echo off>"%sys%:\%ASN%Boot.cmd"
echo chcp 65001^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
%ifNdef% only copy /y "%Script%" "%ScriptC%">nul 2>&1
%ifNdef% only echo if defined SAFEBOOT_OPTION start ^"^" ^"%ScriptC%^" %BootArgs% >>"%sys%:\%ASN%Boot.cmd"
%ifNdef% only echo if defined SAFEBOOT_OPTION if ^"%%~1^"=="service" (reg add "HKLM\%smw%\%cv%\RunOnce" /v "*%ASN%" /t %sz% /d "cmd.exe /c \"%sys%:\%ASN%Wait.cmd\"" /f^&goto :RestoreBoot)>>"%sys%:\%ASN%Boot.cmd"
echo sc stop 0%ASN%^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo taskkill /im %ASN%.exe /f^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo sc delete 0%ASN%^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo :RestoreBoot>>"%sys%:\%ASN%Boot.cmd"
echo bcdedit /timeout "%boottimeout%" >>"%sys%:\%ASN%Boot.cmd"
%ifdef% displaybootmenu echo bcdedit /set {bootmgr} displaybootmenu %displaybootmenu% >>"%sys%:\%ASN%Boot.cmd"
%ifNdef% displaybootmenu echo bcdedit /deletevalue {bootmgr} displaybootmenu >>"%sys%:\%ASN%Boot.cmd"
%ifdef% default echo bcdedit /default %default% >>"%sys%:\%ASN%Boot.cmd"
echo bcdedit /delete {%guid%} /f^|^|%psc% -c "$GUID = ((bcdedit /v | Out-String) -split '\r?\n\r?\n' | Where-Object { $_ -match 'description\s+safe mode' } | ForEach-Object { ([regex]::Match($_, '{[a-f0-9-]+}')).Value }); $GUID | Where-Object { $_ } | ForEach-Object { bcdedit /delete $_ /f }">>"%sys%:\%ASN%Boot.cmd"
echo reg delete "HKLM\%scs%\0%ASN%" /f>>"%sys%:\%ASN%Boot.cmd"
echo reg delete "HKLM\%scc%\SafeBoot\Minimal\0%ASN%" /f>>"%sys%:\%ASN%Boot.cmd"
(%rq% "HKLM\%scc%\SafeBoot\Minimal\Win%df%">nul 2>&1)&&(
	%reg% copy "HKLM\%scc%\SafeBoot\Minimal\Win%df%" "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" /s /f>nul 2>&1
	%rd% "HKLM\%scc%\SafeBoot\Minimal\Win%df%" /f>nul 2>&1
	%ifdef% only echo reg copy "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" "HKLM\%scc%\SafeBoot\Minimal\Win%df%" /s /f>>"%sys%:\%ASN%Boot.cmd"
	%ifdef% only echo reg delete "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" /f>>"%sys%:\%ASN%Boot.cmd"
)
if [%EventLog%]==[0x1] echo reg add "HKLM\%scc%\WMI\Autologger\EventLog-System\{555908d1-a6d7-4695-8e1e-26931d2012f4}" /v %el%d %d1% >>"%sys%:\%ASN%Boot.cmd"
%ifdef% only goto :SkipWaitCmd
echo ^@echo off>>"%sys%:\%ASN%Wait.cmd"
echo chcp 65001 ^>nul>>"%sys%:\%ASN%Wait.cmd"
echo del /f /q ^"%sys%:\%ASN%Boot.cmd^">>"%sys%:\%ASN%Wait.cmd"
%ifNdef% Lang (echo title WAIT>>"%sys%:\%ASN%Wait.cmd")  else (echo title Ждите>>"%sys%:\%ASN%Wait.cmd")
echo :StartWait>>"%sys%:\%ASN%Wait.cmd"
echo cls>>"%sys%:\%ASN%Wait.cmd"
%ifNdef% Lang (echo echo Please wait...>>"%sys%:\%ASN%Wait.cmd") else (echo echo Пожалуйста ожидайте...>>"%sys%:\%ASN%Wait.cmd")
echo echo.>>"%sys%:\%ASN%Wait.cmd"
echo if exist "%sys%:\%AS%.log" type "%sys%:\%AS%.log">>"%sys%:\%ASN%Wait.cmd"
echo for /f %%%%a in ('tasklist /fi "imagename eq cmd.exe" ^^^| find /c "cmd.exe"') do set count=%%%%a>>"%sys%:\%ASN%Wait.cmd"
echo if %%count%% lss 3 ( >>"%sys%:\%ASN%Wait.cmd"
echo timeout /t 3 ^>nul>>"%sys%:\%ASN%Wait.cmd"
echo cls>>"%sys%:\%ASN%Wait.cmd"
%ifNdef% Lang (echo echo Something went wrong...>>"%sys%:\%ASN%Wait.cmd") else (echo echo Что-то пошло не так...>>"%sys%:\%ASN%Wait.cmd")
%ifNdef% Lang (echo echo Reboot after 5 sec...>>"%sys%:\%ASN%Wait.cmd") else (echo echo Перезагрузка через 5 сек...>>"%sys%:\%ASN%Wait.cmd")
%ifNdef% Lang (echo echo Something went wrong...^>^>^"%sys%:\%AS%.log^">>"%sys%:\%ASN%Wait.cmd") else (echo echo Что-то пошло не так...^>^>^"%sys%:\%AS%.log^">>"%sys%:\%ASN%Wait.cmd")
echo timeout /t 5 ^>nul>>"%sys%:\%ASN%Wait.cmd"
echo shutdown /r /f /t 1 >>"%sys%:\%ASN%Wait.cmd"
echo del /f /q ^"%sys%:\%ASN%.exe^">>"%sys%:\%ASN%Wait.cmd"
echo del /f /q ^"%sys%:\%ASN%bcd.exe^">>"%sys%:\%ASN%Wait.cmd"
echo del /f /q ^"%sys%:\%ASN%Boot.cmd^">>"%sys%:\%ASN%Wait.cmd"
echo del /f /q ^"%sys%:\%ASN%Wait.cmd^">>"%sys%:\%ASN%Wait.cmd"
echo del /f /q ^"%sys%:\%ASN%.cmd^">>"%sys%:\%ASN%Wait.cmd"
echo ) >>"%sys%:\%ASN%Wait.cmd"
echo timeout /T 1 ^>nul>>"%sys%:\%ASN%Wait.cmd"
echo goto :StartWait>>"%sys%:\%ASN%Wait.cmd"
:SkipWaitCmd
echo del /f /q ^"%sys%:\%ASN%.exe^">>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%bcd.exe^">>"%sys%:\%ASN%Boot.cmd"
%ifNdef% only echo if not defined SAFEBOOT_OPTION goto :AbortSafe>>"%sys%:\%ASN%Boot.cmd"
echo if ^"%%~1^"=="service" (del /f /q ^"%sys%:\%ASN%Boot.cmd^"^&exit)>>"%sys%:\%ASN%Boot.cmd"
%ifdef% only echo del /f /q ^"%sys%:\%ASN%Boot.cmd^"^&exit>>"%sys%:\%ASN%Boot.cmd"
echo title Helper>>"%sys%:\%ASN%Boot.cmd"
echo :StartWait>>"%sys%:\%ASN%Boot.cmd"
echo cls>>"%sys%:\%ASN%Boot.cmd"
%ifNdef% Lang (echo echo The main script is running...>>"%sys%:\%ASN%Boot.cmd") else (echo echo Основной скрипт выполняется...>>"%sys%:\%ASN%Boot.cmd")
%ifNdef% Lang (echo echo Do not close this window>>"%sys%:\%ASN%Boot.cmd") else (echo echo Не закрывайте это окно>>"%sys%:\%ASN%Boot.cmd")
echo for /f %%%%a in ('tasklist /fi "imagename eq cmd.exe" ^^^| find /c "cmd.exe"') do set count=%%%%a>>"%sys%:\%ASN%Boot.cmd"
echo if %%count%% lss 3 ( >>"%sys%:\%ASN%Boot.cmd"
echo timeout /t 3 ^>nul>>"%sys%:\%ASN%Boot.cmd"
echo cls>>"%sys%:\%ASN%Boot.cmd"
%ifNdef% Lang (echo echo Something went wrong...>>"%sys%:\%ASN%Boot.cmd") else (echo echo Что-то пошло не так...>>"%sys%:\%ASN%Boot.cmd")
%ifNdef% Lang (echo echo Reboot after 5 sec...>>"%sys%:\%ASN%Boot.cmd") else (echo echo Перезагрузка через 5 сек...>>"%sys%:\%ASN%Boot.cmd")
%ifNdef% Lang (echo echo Something went wrong...^>^>^"%sys%:\%AS%.log^">>"%sys%:\%ASN%Boot.cmd") else (echo echo Что-то пошло не так...^>^>^"%sys%:\%AS%.log^">>"%sys%:\%ASN%Boot.cmd")
echo timeout /t 5 ^>nul>>"%sys%:\%ASN%Boot.cmd"
echo shutdown /r /f /t 1 >>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%.exe^">>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%bcd.exe^">>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%Boot.cmd^">>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%Wait.cmd^">>"%sys%:\%ASN%Boot.cmd"
echo ) >>"%sys%:\%ASN%Boot.cmd"
echo timeout /T 1 ^>nul>>"%sys%:\%ASN%Boot.cmd"
echo goto :StartWait>>"%sys%:\%ASN%Boot.cmd"
%ifdef% only exit /b
echo :AbortSafe>>"%sys%:\%ASN%Boot.cmd"
echo reg query "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off"^>nul 2^>^&^1^&^&(reg copy "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" "HKLM\%scc%\SafeBoot\Minimal\Win%df%" /s /f^>nul 2^>^&^1^&reg delete "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" /f^>nul 2^>^&^1)>>"%sys%:\%ASN%Boot.cmd"
echo reg delete %ASR% /f^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo reg delete "HKLM\%smw%\%cv%\RunOnce" /v "*%ASN%" /f^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%Wait.cmd^"^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%.cmd^"^>nul 2^>^&^1>>"%sys%:\%ASN%Boot.cmd"
echo del /f /q ^"%sys%:\%ASN%Boot.cmd^"^&exit>>"%sys%:\%ASN%Boot.cmd"
exit /b

:SafeFail
chcp 65001 >nul 2>&1
%sc% delete 0%ASN%>nul 2>&1
%rd% "HKLM\%scc%\SafeBoot\Minimal\0%ASN%" /f>nul 2>&1
del /f /q "%sys%:\%ASN%.exe" "%sys%:\%ASN%bcd.exe">nul 2>&1
del /f /q "%sys%:\%ASN%Boot.cmd">nul 2>&1
%ifdef% guid %bcdedit% /delete {%guid%} /f>nul 2>&1
%bcdedit% /timeout "%boottimeout%">nul 2>&1
%ifdef% displaybootmenu (%bcdedit% /set {bootmgr} displaybootmenu %displaybootmenu%>nul 2>&1) else (%bcdedit% /deletevalue {bootmgr} displaybootmenu>nul 2>&1)
if [%EventLog%]==[0x1] %ra% "HKLM\%scc%\WMI\Autologger\EventLog-System\{555908d1-a6d7-4695-8e1e-26931d2012f4}" /v %el%d %d1%>nul 2>&1
%err% "Error enabling reboot in safe mode" "Ошибка включения перезагрузки в безопасный режим"
exit

:SaveState
%ra% %ASR% /v "Save" /t %sz% /d "%save:~0,-1%" /f >nul 2>&1
%ra% %ASR% /v "Name" /t %sz% /d "%ASN%" /f >nul 2>&1
%ifdef% NotDisableSecHealth %ra% %ASR% /v "NotDisableSecHealth" /t %sz% /d 1 /f >nul 2>&1
%ifdef% NotHideSystray %ra% %ASR% /v "NotHideSystray" /t %sz% /d 1 /f >nul 2>&1
%ifdef% NotDisableWscsvc %ra% %ASR% /v "NotDisableWscsvc" /t %sz% /d 1 /f >nul 2>&1
%ifdef% DisableAppLocker %ra% %ASR% /v "DisableAppLocker" /t %sz% /d 1 /f >nul 2>&1
%ifdef% DisableCIPolicies %ra% %ASR% /v "DisableCIPolicies" /t %sz% /d 1 /f >nul 2>&1
%ifdef% DisablePkcsPolicies %ra% %ASR% /v "DisablePkcsPolicies" /t %sz% /d 1 /f >nul 2>&1
%ifdef% UseReboot2Safe %ra% %ASR% /v "UseReboot2Safe" /t %sz% /d 1 /f >nul 2>&1
%ifdef% Reboot2Safe4Restore %ra% %ASR% /v "Reboot2Safe4Restore" /t %sz% /d 1 /f >nul 2>&1
%ifdef% NoReboot4Restore %ra% %ASR% /v "NoReboot4Restore" /t %sz% /d 1 /f >nul 2>&1
%ifdef% ResetPlatform %ra% %ASR% /v "ResetPlatform" /t %sz% /d 1 /f >nul 2>&1
%ifdef% NoReboot %ra% %ASR% /v "NoReboot" /t %sz% /d 1 /f >nul 2>&1
%ifdef% TryBypassTamper %ra% %ASR% /v "TryBypassTamper" /t %sz% /d 1 /f >nul 2>&1
exit /b

:BcdService
del /f /q "%temp%\%ASN%bcd.cs">nul 2>&1
echo using System;using System.Runtime.InteropServices;using System.ServiceProcess;>>"%temp%\%ASN%bcd.cs"
echo public class BcdSvc:ServiceBase{[DllImport("bcd.dll")]public static extern int BcdOpenSystemStore(out IntPtr s);[DllImport("bcd.dll")]public static extern int BcdOpenObject(IntPtr s,ref Guid i,out IntPtr o);[DllImport("bcd.dll")]public static extern int BcdSetElementData(IntPtr o,uint e,byte[] b,int z);[DllImport("bcd.dll")]public static extern int BcdFlushStore(IntPtr s);static string gs="%guid%";public BcdSvc(){ServiceName="BcdSvc%ASN%";}>>"%temp%\%ASN%bcd.cs"
echo protected override void OnStart(string[] a){try{Guid g;if(!Guid.TryParse(gs,out g)){Environment.Exit(1);return;}Guid bm=new Guid("9dea862c-5cdd-4e70-acc1-f32b344d4795");IntPtr s=IntPtr.Zero,o=IntPtr.Zero,m=IntPtr.Zero;byte[] b=new byte[8];if(BcdOpenSystemStore(out s)!=0){Environment.Exit(1);return;}if(BcdOpenObject(s,ref g,out o)!=0){Environment.Exit(1);return;}if(BcdSetElementData(o,0x250000C2,b,8)!=0){Environment.Exit(1);return;}if(BcdSetElementData(o,0x250000F0,b,8)!=0){Environment.Exit(1);return;}if(BcdOpenObject(s,ref bm,out m)!=0){Environment.Exit(1);return;}if(BcdSetElementData(m,0x23000003,g.ToByteArray(),16)!=0){Environment.Exit(1);return;}if(BcdSetElementData(o,0x25000080,b,8)!=0){Environment.Exit(1);return;}if(BcdFlushStore(s)!=0){Environment.Exit(1);return;}}catch{Environment.Exit(1);}finally{Stop();}}>>"%temp%\%ASN%bcd.cs"
echo protected override void OnStop(){}public static void Main(){ServiceBase.Run(new BcdSvc());}}>>"%temp%\%ASN%bcd.cs"
%csc% /nologo /target:exe /out:"%sys%:\%ASN%bcd.exe" /r:System.ServiceProcess.dll "%temp%\%ASN%bcd.cs"||(del /f /q "%temp%\%ASN%bcd.cs"&exit /b 1)
%sc% create BcdSvc%ASN% binPath= "%sys%:\%ASN%bcd.exe" start= demand >nul 2>&1
%sc% start BcdSvc%ASN% >nul 2>&1
%timeout% /t 1 >nul
%sc% stop BcdSvc%ASN% >nul 2>&1
%sc% delete BcdSvc%ASN% >nul 2>&1
del /f /q "%sys%:\%ASN%bcd.exe" "%temp%\%ASN%bcd.cs">nul 2>&1
if exist "%sys%:\%ASN%bcd.exe" (%tk% /im %ASN%bcd.exe /f>nul 2>&1&del /f /q "%sys%:\%ASN%bcd.exe">nul 2>&1)
exit /b

:Reboot2Normal
%msg% "The computer will now reboot." "Компьютер сейчас перезагрузится."
del /f /q "%sys%:\%AS%.log">nul 2>&1
del /f /q "%sys%:\%ASN%Wait.cmd">nul 2>&1
del /f /q "%sys%:\%ASN%Boot.cmd">nul 2>&1
del /f /q "%sys%:\%ASN%.exe" "%sys%:\%ASN%bcd.exe">nul 2>&1
%rd% %ASR% /f >nul 2>&1
%rd% "HKLM\%smw%\%cv%\RunOnce" /v "*%ASN%" /f >nul 2>&1
%ifdef% SAFEBOOT_OPTION (del /f /q "%sys%:\%ASN%.cmd">nul 2>&1&%shutdown% /r /f /t 0)
%ifNdef% SAFEBOOT_OPTION %shutdown% /r /f /t 3 /c "Reboot"
%timeout% /t 4
exit

:TrustedRun
%msg% "Getting Trusted Installer privileges..." "Получение привилегий Trusted Installer..."
%ifdef% SAFEBOOT_OPTION (%rq% "HKLM\%scc%\SafeBoot\Minimal\TrustedInstaller">nul 2>&1||%ra% "HKLM\%scc%\SafeBoot\Minimal\TrustedInstaller" /ve /t %sz% /d "Service" /f>nul 2>&1)
%sc% config "TrustedInstaller" start= demand>nul 2>&1
%sc% start "TrustedInstaller">nul 2>&1
set "TIFile=%temp%\%ASN%TI.ps1"
del /f /q "%TIFile%">nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "$null|Out-File -FilePath $env:TIFile -Encoding UTF8">nul 2>&1
chcp 65001 >nul 2>&1
if "%~1"=="" echo $AppFullPath=($env:runasti+'').TrimStart()>>"%TIFile%"
if "%~1"=="1" (echo $AppFullPath='' + [char]34 + $env:Script + [char]34 + ' ' + $env:args>>"%TIFile%"&echo $RequireTI=$true>>"%TIFile%") else (echo $RequireTI=$false>>"%TIFile%")
if "%~1"=="2" echo $AppFullPath=$env:cmd>>"%TIFile%"
if "%~1"=="3" echo $AppFullPath='powershell.exe -MTA -NoP -NoL -EP Bypass'>>"%TIFile%"
if "%~1"=="4" echo $AppFullPath=''+$env:sys+':\windows\regedit.exe'>>"%TIFile%"
echo [string]$GetTokenAPI=@'>>"%TIFile%"
echo using System;using System.Diagnostics;using System.Runtime.InteropServices;using System.Security.Principal;using System.Text;namespace WinAPI{internal static class WinBase{[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]internal struct STARTUPINFO{public Int32 cb;public string lpReserved;public string lpDesktop;public string lpTitle;public uint dwX;public uint dwY;public uint dwXSize;public uint dwYSize;public uint dwXCountChars;public uint dwYCountChars;public uint dwFillAttribute;public uint dwFlags;public Int16 wShowWindow;public Int16 cbReserved2;public IntPtr lpReserved2;public IntPtr hStdInput;public IntPtr hStdOutput;public IntPtr hStdError;}[StructLayout(LayoutKind.Sequential)]internal struct PROCESS_INFORMATION{public IntPtr hProcess;public IntPtr hThread;public uint dwProcessId;public uint dwThreadId;}}>>"%TIFile%"
echo internal static class WinNT{[StructLayout(LayoutKind.Sequential,Pack=1)]internal struct TokPriv1Luid{public uint PrivilegeCount;public long Luid;public UInt32 Attributes;}}internal static class Advapi32{[DllImport("advapi32.dll",SetLastError=true)]public static extern bool OpenProcessToken(IntPtr ProcessHandle,UInt32 DesiredAccess,out IntPtr TokenHandle);[DllImport("advapi32.dll",SetLastError=true,CharSet=CharSet.Auto)]public extern static bool DuplicateTokenEx(IntPtr hExistingToken,uint dwDesiredAccess,IntPtr lpTokenAttributes,uint ImpersonationLevel,uint TokenType,out IntPtr phNewToken);>>"%TIFile%"
echo [DllImport("advapi32.dll",SetLastError=true,CharSet=CharSet.Auto)]internal static extern bool LookupPrivilegeValue(string lpSystemName,string lpName,ref long lpLuid);[DllImport("advapi32.dll",SetLastError=true)]internal static extern bool AdjustTokenPrivileges(IntPtr TokenHandle,bool DisableAllPrivileges,ref WinNT.TokPriv1Luid NewState,UInt32 Zero,IntPtr Null1,IntPtr Null2);[DllImport("advapi32.dll",SetLastError=true,CharSet=CharSet.Unicode)]public static extern bool CreateProcessAsUserW(IntPtr hToken,string lpApplicationName,string lpCommandLine,IntPtr lpProcessAttributes,IntPtr lpThreadAttributes,bool bInheritHandles,uint dwCreationFlags,IntPtr lpEnvironment,string lpCurrentDirectory,ref WinBase.STARTUPINFO lpStartupInfo,out WinBase.PROCESS_INFORMATION lpProcessInformation);>>"%TIFile%"
echo [DllImport("advapi32.dll",SetLastError=true,CharSet=CharSet.Unicode)]public static extern bool CreateProcessWithTokenW(IntPtr hToken,uint dwLogonFlags,string lpApplicationName,string lpCommandLine,uint dwCreationFlags,IntPtr lpEnvironment,string lpCurrentDirectory,ref WinBase.STARTUPINFO lpStartupInfo,out WinBase.PROCESS_INFORMATION lpProcessInformation);[DllImport("advapi32.dll",SetLastError=true)]public static extern bool SetTokenInformation(IntPtr TokenHandle,uint TokenInformationClass,ref IntPtr TokenInformation,int TokenInformationLength);[DllImport("advapi32.dll",SetLastError=true)]public static extern bool RevertToSelf();}>>"%TIFile%"
echo internal static class Kernel32{[DllImport("kernel32.dll",SetLastError=true)]public static extern IntPtr OpenProcess(uint processAccess,bool bInheritHandle,int processId);[DllImport("kernel32.dll",SetLastError=true)]public static extern bool CloseHandle(IntPtr hObject);[DllImport("kernel32.dll",SetLastError=true)]public static extern IntPtr GetCurrentProcess();}internal static class Userenv{[DllImport("userenv.dll",SetLastError=true)]public static extern bool CreateEnvironmentBlock(ref IntPtr lpEnvironment,IntPtr hToken,bool bInherit);}>>"%TIFile%"
echo public static class ProcessConfig{private enum P{SeAssignPrimaryTokenPrivilege,SeBackupPrivilege,SeIncreaseQuotaPrivilege,SeLoadDriverPrivilege,SeManageVolumePrivilege,SeRestorePrivilege,SeSecurityPrivilege,SeShutdownPrivilege,SeSystemEnvironmentPrivilege,SeSystemTimePrivilege,SeTakeOwnershipPrivilege,SeTrustedCredmanAccessPrivilege,SeUndockPrivilege,SeDebugPrivilege,SeImpersonatePrivilege,SeTcbPrivilege};private static void EnablePrivs(IntPtr h){WinNT.TokPriv1Luid tp;tp.PrivilegeCount=1;tp.Luid=0;tp.Attributes=2;try{foreach(string p in Enum.GetNames(typeof(P))){if(Advapi32.LookupPrivilegeValue(null,p,ref tp.Luid))Advapi32.AdjustTokenPrivileges(h,false,ref tp,0,IntPtr.Zero,IntPtr.Zero);}}catch{}}>>"%TIFile%"
echo private static IntPtr GetTok(int pid){IntPtr hDup=IntPtr.Zero;IntPtr hProc=Kernel32.OpenProcess(0x1000,false,pid);if(hProc!=IntPtr.Zero){IntPtr hTok;if(Advapi32.OpenProcessToken(hProc,0x000A,out hTok)){if(!Advapi32.DuplicateTokenEx(hTok,0xF01FF,IntPtr.Zero,2,1,out hDup))Advapi32.DuplicateTokenEx(hTok,0xF01FF,IntPtr.Zero,3,1,out hDup);Kernel32.CloseHandle(hTok);}Kernel32.CloseHandle(hProc);}return hDup;}>>"%TIFile%"
echo public static StructOut Run(string cmd,bool reqTI){uint err=0;IntPtr hSys=IntPtr.Zero;IntPtr hTI=IntPtr.Zero;IntPtr hCur;if(Advapi32.OpenProcessToken(Kernel32.GetCurrentProcess(),0x0028,out hCur)){EnablePrivs(hCur);Kernel32.CloseHandle(hCur);}string wl=Encoding.UTF8.GetString(new byte[]{119,105,110,108,111,103,111,110});string ti=Encoding.UTF8.GetString(new byte[]{84,114,117,115,116,101,100,73,110,115,116,97,108,108,101,114});Process[] procs=Process.GetProcessesByName(wl);if(procs.Length^>0)hSys=GetTok(procs[0].Id);if(hSys==IntPtr.Zero){foreach(Process p in Process.GetProcesses()){if(p.Id^<=4)continue;IntPtr tmp=GetTok(p.Id);if(tmp!=IntPtr.Zero){try{using(WindowsIdentity id=new WindowsIdentity(tmp)){if(id.IsSystem){hSys=tmp;break;}}}catch{}if(hSys==IntPtr.Zero)Kernel32.CloseHandle(tmp);}}}>>"%TIFile%"
echo if(hSys==IntPtr.Zero)return new StructOut{ExitCode=1};bool isSys=false;try{using(WindowsIdentity cid=WindowsIdentity.GetCurrent()){isSys=cid.IsSystem;}}catch{}try{WindowsIdentity.Impersonate(hSys);}catch{}for(int i=0;i^<30;i++){Process[] tiProcs=Process.GetProcessesByName(ti);if(tiProcs.Length^>0){hTI=GetTok(tiProcs[0].Id);if(hTI!=IntPtr.Zero)break;}System.Threading.Thread.Sleep(100);}try{Advapi32.RevertToSelf();}catch{}if(reqTI^&^&hTI==IntPtr.Zero^&^&isSys){Kernel32.CloseHandle(hSys);return new StructOut{ExitCode=1};}IntPtr hFinal=(hTI!=IntPtr.Zero)?hTI:hSys;if(hTI!=IntPtr.Zero^&^&hSys!=IntPtr.Zero)Kernel32.CloseHandle(hSys);EnablePrivs(hFinal);try{WindowsIdentity.Impersonate(hFinal);}catch{}int curSid=Process.GetCurrentProcess().SessionId;IntPtr sid=new IntPtr(curSid);Advapi32.SetTokenInformation(hFinal,12,ref sid,4);>>"%TIFile%"
echo WinBase.PROCESS_INFORMATION pi=new WinBase.PROCESS_INFORMATION();IntPtr env=IntPtr.Zero;Userenv.CreateEnvironmentBlock(ref env,hFinal,true);WinBase.STARTUPINFO si=new WinBase.STARTUPINFO();si.cb=Marshal.SizeOf(si);if(curSid!=0)si.lpDesktop="winsta0\\default";si.dwFlags=1;si.wShowWindow=5;if(!Advapi32.CreateProcessAsUserW(hFinal,null,cmd,IntPtr.Zero,IntPtr.Zero,false,0x0410,env,null,ref si,out pi)){if(!Advapi32.CreateProcessWithTokenW(hFinal,1,null,cmd,0x0410,env,null,ref si,out pi))err=1;}if(pi.hProcess!=IntPtr.Zero)Kernel32.CloseHandle(pi.hProcess);if(pi.hThread!=IntPtr.Zero)Kernel32.CloseHandle(pi.hThread);try{Advapi32.RevertToSelf();}catch{}Kernel32.CloseHandle(hFinal);return new StructOut{ExitCode=err};}[StructLayout(LayoutKind.Sequential)]public struct StructOut{public uint ExitCode;}}}>>"%TIFile%"
echo '@>>"%TIFile%"
echo if (-not ('WinAPI.ProcessConfig' -as [type] )){$cp=[System.CodeDom.Compiler.CompilerParameters]::new(@('System.dll'))>>"%TIFile%"
echo $cp.TempFiles=[System.CodeDom.Compiler.TempFileCollection]::new($null,$false)>>"%TIFile%"
echo $cp.GenerateInMemory=$true>>"%TIFile%"
echo $cp.CompilerOptions='/platform:anycpu /nologo'>>"%TIFile%"
echo Add-Type -TypeDefinition $GetTokenAPI -Language CSharp -ErrorAction Stop -CompilerParameters $cp}>>"%TIFile%"
echo $StructOut=[WinAPI.ProcessConfig]::Run($AppFullPath,$RequireTI)>>"%TIFile%"
echo exit $StructOut.ExitCode>>"%TIFile%"
chcp 437 >nul 2>&1
start "" /wait %psc% -f "%TIFile%"
set "trusted=%errorlevel%"
chcp 65001 >nul 2>&1
set runasti=
del /f /q "%TIFile%">nul 2>&1
set "TIFile="
exit /b %trusted%

:Backup
if exist "%save%MySecurityDefaults.reg" goto :EndBackup
%msg% "Creating a recovery point if recovery is enabled..." "Создание точки восстановления, если восстановление включено..."
chcp 437 >nul 2>&1
%psc% -c "try { Checkpoint-Computer -Description '%AS% Script Backup %date% %time%' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop -WarningAction Stop } catch { exit 1 }"
set restorepoint=%errorlevel%
chcp 65001 >nul 2>&1
if "%restorepoint%"=="0" (echo OK) else (%msg% "Skip" "Пропуск")
call :RegSave
if exist "%sysdir%GroupPolicy\Machine\Registry.pol" %msg% "Backup %sysdir%GroupPolicy\Machine\Registry.pol..." "Бэкап %sysdir%GroupPolicy\Machine\Registry.pol..."&md "%save%GroupPolicy\Machine">nul 2>&1&copy /b /y "%sysdir%GroupPolicy\Machine\Registry.pol" "%save%GroupPolicy\Machine\Registry.pol">nul 2>&1
if exist "%sysdir%GroupPolicy\User\Registry.pol" %msg% "Backup %sysdir%GroupPolicy\User\Registry.pol..." "Бэкап %sysdir%GroupPolicy\User\Registry.pol..."&md "%save%GroupPolicy\User">nul 2>&1&copy /b /y "%sysdir%GroupPolicy\User\Registry.pol" "%save%GroupPolicy\User\Registry.pol">nul 2>&1
del /f /q "%temp%\hkcu.txt" "%temp%\hklm.txt">nul 2>&1
%msg% "Backup security settings from the HKCU registry key..." "Бэкап настроек безопасности из раздела реестра HKCU..."
call :HKCU_List
call :BackupReg "hkcu.list" "hkcu.txt"
%msg% "Backup security settings from the HKLM registry key..." "Бэкап настроек безопасности из раздела реестра HKLM..."
call :HKLM_List
call :BackupReg "hklm.list" "hklm.txt"
if exist "%temp%\hkcu.txt" copy /b "%temp%\hkcu.txt"+"%temp%\hklm.txt" "%save%MySecurityDefaults.reg">nul 2>&1
if not exist "%temp%\hkcu.txt" move /y "%temp%\hklm.txt" "%save%MySecurityDefaults.reg">nul 2>&1
echo "%save%MySecurityDefaults.reg"
:EndBackup
del /f/q "%temp%\hkcu.txt">nul 2>&1
del /f/q "%temp%\hklm.txt">nul 2>&1
del /f /q "%hc%">nul 2>&1
del /f /q "%hl%">nul 2>&1
exit /b

:RegSave
if exist "%regback%\SOFTWARE" if exist "%regback%\SYSTEM" goto :SkipRegSave
%msg% "Creating a complete copy of the registry in" "Создание полной копии реестра в"
echo %regback%
if not exist "%regback%" md "%regback%">nul 2>&1
%msg% "Creating full copy of HKLM\SOFTWARE" "Создание полной копии HKLM\SOFTWARE"
%rs% HKLM\SOFTWARE "%regback%\SOFTWARE" /y>nul 2>&1
%msg% "Creating full copy of HKLM\SYSTEM" "Создание полной копии HKLM\SYSTEM"
%rs% HKLM\SYSTEM "%regback%\SYSTEM" /y>nul 2>&1
:SkipRegSave
exit /b

:BackupReg
set "out=%temp%\%ASN%Backup.ps1"
del /f /q "%out%">nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "$null|Out-File -FilePath $env:out -Encoding UTF8">nul 2>&1
chcp 65001 >nul 2>&1
echo $I="%temp%\%~1">>"%out%"
echo $F="%temp%\%~2">>"%out%"
echo $O=New-Object System.Text.StringBuilder>>"%out%"
echo if($F -ne "%temp%\hklm.txt"){[void]$O.AppendLine("Windows Registry Editor Version 5.00")}>>"%out%"
echo if($F -eq "%temp%\hklm.txt"){if(![System.IO.File]::Exists("%temp%\hkcu.txt")){[void]$O.AppendLine("Windows Registry Editor Version 5.00")}}>>"%out%"
echo [void]$O.AppendLine("")>>"%out%"
echo function EscName($n){return $n.Replace('\', '\\').Replace('"', '\"')}>>"%out%"
echo function Format-RegVal($rk, $name){>>"%out%"
echo   $VK=$rk.GetValueKind($name)>>"%out%"
echo   $V=$rk.GetValue($name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)>>"%out%"
echo   if($VK -eq "DWord"){return "dword:$("{0:X8}" -f ([int64]$V -band 0xFFFFFFFFL))"}>>"%out%"
echo   if($VK -eq "QWord"){return "hex(b):" + [System.BitConverter]::ToString([System.BitConverter]::GetBytes([int64]$V)).Replace("-",",").ToLower()}>>"%out%"
echo   if($VK -eq "Binary"){if(!$V -or $V.Length -eq 0){return "hex:"} return "hex:" + [System.BitConverter]::ToString([byte[]]$V).Replace("-",",").ToLower()}>>"%out%"
echo   if($VK -eq "MultiString"){if(!$V -or $V.Length -eq 0){return "hex(7):00,00"} $bytes=[System.Text.Encoding]::Unicode.GetBytes(($V -join "`0") + "`0`0"); return "hex(7):" + [System.BitConverter]::ToString($bytes).Replace("-",",").ToLower()}>>"%out%"
echo   if($VK -eq "ExpandString"){if($null -eq $V){return "hex(2):00,00"} $bytes=[System.Text.Encoding]::Unicode.GetBytes($V.ToString() + "`0"); return "hex(2):" + [System.BitConverter]::ToString($bytes).Replace("-",",").ToLower()}>>"%out%"
echo   if($VK -eq "None"){if(!$V -or $V.Length -eq 0){return "hex(0):"} return "hex(0):"+[System.BitConverter]::ToString([byte[]]$V).Replace("-",",").ToLower()}>>"%out%"
echo   if($VK -ne "String"){if(!$V -or $V.Length -eq 0){return "hex($([int]$VK)):"} return "hex($([int]$VK)):"+[System.BitConverter]::ToString([byte[]]$V).Replace("-",",").ToLower()}>>"%out%"
echo   if($null -eq $V){return '""'}>>"%out%"
echo   $escaped = $V.ToString().Replace('\', '\\').Replace('"', '\"')>>"%out%"
echo   return """$escaped""">>"%out%"
echo }>>"%out%"
echo foreach($line in [System.IO.File]::ReadLines($I)){$l=$line.Trim()>>"%out%"
echo if($l -eq ""){continue}>>"%out%"
echo $t=$l.Split(',')>>"%out%"
echo $P=$t[0]>>"%out%"
echo $K=if($t.Count -gt 1){$t[1]}else{""}>>"%out%"
echo $S=$P.Replace("HKCU:","HKEY_CURRENT_USER").Replace("HKLM:","HKEY_LOCAL_MACHINE").Replace("HKU:","HKEY_USERS")>>"%out%"
echo $regKey = $null>>"%out%"
echo try {>>"%out%"
echo   $hiveStr,$pathStr = $P.Split(':',2); if($pathStr.StartsWith('\')){$pathStr = $pathStr.Substring(1)}>>"%out%"
echo   $hive = switch($hiveStr){"HKCU"{[Microsoft.Win32.Registry]::CurrentUser}"HKLM"{[Microsoft.Win32.Registry]::LocalMachine}"HKU"{[Microsoft.Win32.Registry]::Users}}>>"%out%"
echo   if($hive){$regKey = $hive.OpenSubKey($pathStr, $false)}>>"%out%"
echo   if($regKey){>>"%out%"
echo     [void]$O.AppendLine("[$S]")>>"%out%"
echo     if($K -eq ""){>>"%out%"
echo       foreach($vn in $regKey.GetValueNames()){>>"%out%"
echo         $formatted = Format-RegVal $regKey $vn>>"%out%"
echo         if($vn -eq "") { [void]$O.AppendLine("@=$formatted") } else { $en = EscName $vn; [void]$O.AppendLine("""$en""=$formatted") }>>"%out%"
echo       }>>"%out%"
echo     } else {>>"%out%"
echo       $ek = EscName $K>>"%out%"
echo       if($regKey.GetValueNames() -contains $K){>>"%out%"
echo         $formatted = Format-RegVal $regKey $K>>"%out%"
echo         [void]$O.AppendLine("""$ek""=$formatted")>>"%out%"
echo       } else {>>"%out%"
echo         [void]$O.AppendLine("""$ek""=-")>>"%out%"
echo       }>>"%out%"
echo     }>>"%out%"
echo     [void]$O.AppendLine("")>>"%out%"
echo   } else {>>"%out%"
echo     if(-not $O.ToString().Contains("[-$S]")){[void]$O.AppendLine("[-$S]"); [void]$O.AppendLine("")}>>"%out%"
echo   }>>"%out%"
echo } catch {} finally {if($regKey){$regKey.Close()}}>>"%out%"
echo }>>"%out%"
echo $enc = if($F -eq "%temp%\hklm.txt" -and [System.IO.File]::Exists("%temp%\hkcu.txt")){ New-Object System.Text.UnicodeEncoding($false,$false) } else { [System.Text.Encoding]::Unicode }>>"%out%"
echo [System.IO.File]::WriteAllText($F, $O.ToString(), $enc)>>"%out%"
chcp 437 >nul 2>&1
%psc% -f "%out%">nul 2>&1
chcp 65001 >nul 2>&1
del /f /q "%out%">nul 2>&1
exit /b

:Header
cls
color 0F
			   echo [36m┌──────────────────────────────────────────┐[0m
			   echo [36m│[36m ┌─┐┌─┐┬ ┬┬┬  ┬  ┌─┐┌─┐┐ ┌─┐┌─┐┬─┐┬┌─┐┌┬┐[0m [36m│[0m
               echo [36m│[36m ├─┤│  ├─┤││  │  ├┤ └─┐  └─┐│  ├┬┘│├─┘ │ [0m [36m│[0m
               echo [36m│[36m ┴ ┴└─┴┴ ┴┴┴─┘┴─┘└─┘└─┘  └─┘└─┘┴└─┴┴   ┴ [0m [36m│[0m
			   echo [36m└──────────────────────────────────────────┘[0m
%msg% "[36m Disable Microsoft %df%er[0m       [34m%asv%[0m" "[36m Отключение Microsoft %df%er[0m      [34m%asv%[0m"
echo.
               echo  [33m%WindowsVersion% build %WindowsBuild%[0m
exit /b

:Screen
call :Header
%msg% "[36m────────────────────────────────────────────────────────────────────────────┐[0m" "[36m─────────────────────────────────────────────────────────────────────────────┐[0m"
%msg% " [1;33m[0][0m Current status                                                         [36m│[0m" " [1;33m[0][0m Текущий статус                                                          [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [36mDisable using:[0m                                                             [36m│[0m" " [36mОтключить используя:[0m                                                        [36m│[0m"
%msg% " [32m[1][0m Group Policies                                                         [36m│[0m" " [32m[1][0m Групповые политики                                                      [36m│[0m"
%msg% " [32m[2][0m Group Policies + Registry Settings                                     [36m│[0m" " [32m[2][0m Групповые политики + Настройки реестра                                  [36m│[0m"
%msg% " [32m[3][0m Group Policies + Registry Settings + Disabling Services and drivers    [36m│[0m" " [32m[3][0m Групповые политики + Настройки реестра + Отключение служб и драйверов   [36m│[0m"
%ifdef% ViewBlock %msg% " [32m[4][0m Policies + Settings + Services and drivers + Block launch              [36m│[0m" " [32m[4][0m Политики + Настройки + Службы и драйверы + Блокировка запуска[36m           │[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [33m[5][0m Restore Defaults                                                       [36m│[0m" " [33m[5][0m Восстановить по умолчанию                                               [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [1;34m[6][0m Disable locked functions                                               [36m│[0m" " [1;34m[6][0m Отключение заблокированных функций                                      [36m│[0m"
%msg% " [1;34m[7][0m Reboot menu                                                            [36m│[0m" " [1;34m[7][0m Меню перезагрузки                                                       [36m│[0m"
%msg% " [1;34m[8][0m Run as TrustedInstaller                                                [36m│[0m" " [1;34m[8][0m Меню запуска с правами TrustedInstaller                                 [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┤[0m" "[36m─────────────────────────────────────────────────────────────────────────────┤[0m"
%msg% " [1;35m[9][0m Help and Update                                                        [36m│[0m" " [1;35m[9][0m Помощь и обновление                                                     [36m│[0m"
%msg% " [35m[X][0m Exit                                                                   [36m│[0m" " [35m[X][0m Выход                                                                   [36m│[0m"
%msg% "[36m────────────────────────────────────────────────────────────────────────────┘[0m" "[36m─────────────────────────────────────────────────────────────────────────────┘[0m"
exit /b

:HKCU_List
del /f/q "%hc%">nul 2>&1
echo HKCU:\%shs%,AppAndBrowser_Edge%ss%Off>"%hc%"
echo HKCU:\%shs%,AppAndBrowser_Pua%ss%Off>>"%hc%"
echo HKCU:\%shs%,AppAndBrowser_StoreApps%ss%Off>>"%hc%"
echo HKCU:\%ah%,%el%WebContentEvaluation>>"%hc%"
echo HKCU:\%ah%,PreventOverride>>"%hc%"
echo HKCU:\%ntf%,%el%d>>"%hc%"
echo HKCU:\%att%,SaveZoneInformation>>"%hc%"
echo HKCU:\%att%,HideZoneInfoOnProperties>>"%hc%"
echo HKCU:\%att%,ScanWithAntiVirus>>"%hc%"
echo HKCU:\%smw%\%cv%\Policies\Associations,DefaultFileTypeRisk>>"%hc%"
echo HKCU:\%spm%\Edge,PreventOverride>>"%hc%"
echo HKCU:\%spm%\Edge,%ss%%el%d>>"%hc%"
echo HKCU:\%spm%\Edge,%ss%Pua%el%d>>"%hc%"
echo HKCU:\Software\Microsoft\Edge\%ss%%el%d>>"%hc%"
echo HKCU:\Software\Microsoft\Edge\%ss%Pua%el%d>>"%hc%"
echo HKCU:\%spm%\Windows\%cv%\Internet Settings\Zones\3,180F>>"%hc%"
echo HKCU:\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3,180F>>"%hc%"
for /f "tokens=7 delims=\" %%a in ('%rq% "%plist%" 2^>nul ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-" ^| %findstr% /I /R /V "\.bak$"') do (
	echo HKU:\%%a\%shs%,AppAndBrowser_Edge%ss%Off>>"%hc%"
	echo HKU:\%%a\%shs%,AppAndBrowser_Pua%ss%Off>>"%hc%"
	echo HKU:\%%a\%shs%,AppAndBrowser_StoreApps%ss%Off>>"%hc%"
	echo HKU:\%%a\%ah%,%el%WebContentEvaluation>>"%hc%"
	echo HKU:\%%a\%ah%,PreventOverride>>"%hc%"
	echo HKU:\%%a\%ntf%,%el%d>>"%hc%"
	echo HKU:\%%a\%att%,SaveZoneInformation>>"%hc%"
	echo HKU:\%%a\%att%,HideZoneInfoOnProperties>>"%hc%"
	echo HKU:\%%a\%att%,ScanWithAntiVirus>>"%hc%"
	echo HKU:\%%a\%smw%\%cv%\Policies\Associations,DefaultFileTypeRisk>>"%hc%"
	echo HKU:\%%a\%spm%\Edge,PreventOverride>>"%hc%"
	echo HKU:\%%a\%spm%\Edge,%ss%%el%d>>"%hc%"
	echo HKU:\%%a\%spm%\Edge,%ss%Pua%el%d>>"%hc%"
	echo HKU:\%%a\Software\Microsoft\Edge\%ss%%el%d>>"%hc%"
	echo HKU:\%%a\Software\Microsoft\Edge\%ss%Pua%el%d>>"%hc%"
	echo HKU:\%%a\%spm%\Windows\%cv%\Internet Settings\Zones\3,180F>>"%hc%"
	echo HKU:\%%a\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3,180F>>"%hc%"
)
%rq% "HKU\DefaultUser">nul 2>&1 && (
	echo HKU:\DefaultUser\%shs%,AppAndBrowser_Edge%ss%Off>>"%hc%"
	echo HKU:\DefaultUser\%shs%,AppAndBrowser_Pua%ss%Off>>"%hc%"
	echo HKU:\DefaultUser\%shs%,AppAndBrowser_StoreApps%ss%Off>>"%hc%"
	echo HKU:\DefaultUser\%ah%,%el%WebContentEvaluation>>"%hc%"
	echo HKU:\DefaultUser\%ah%,PreventOverride>>"%hc%"
	echo HKU:\DefaultUser\%ntf%,%el%d>>"%hc%"
	echo HKU:\DefaultUser\%att%,SaveZoneInformation>>"%hc%"
	echo HKU:\DefaultUser\%att%,HideZoneInfoOnProperties>>"%hc%"
	echo HKU:\DefaultUser\%att%,ScanWithAntiVirus>>"%hc%"
	echo HKU:\DefaultUser\%smw%\%cv%\Policies\Associations,DefaultFileTypeRisk>>"%hc%"
	echo HKU:\DefaultUser\%spm%\Edge,PreventOverride>>"%hc%"
	echo HKU:\DefaultUser\%spm%\Edge,%ss%%el%d>>"%hc%"
	echo HKU:\DefaultUser\%spm%\Edge,%ss%Pua%el%d>>"%hc%"
	echo HKU:\DefaultUser\Software\Microsoft\Edge\%ss%%el%d>>"%hc%"
	echo HKU:\DefaultUser\Software\Microsoft\Edge\%ss%Pua%el%d>>"%hc%"
	echo HKU:\DefaultUser\%spm%\Windows\%cv%\Internet Settings\Zones\3,180F>>"%hc%"
	echo HKU:\DefaultUser\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3,180F>>"%hc%"
)
call :ListUWP sechealth
call :ListUWP chxapp
exit /b

:HKLM_List
del /f/q "%hl%">nul 2>&1
echo HKLM:\%scc%\CI\Policy>>"%hl%"
echo HKLM:\%scc%\CI\Config>>"%hl%"
echo HKLM:\%scc%\CI\State>>"%hl%"
echo HKLM:\%scc%\Lsa,LsaCfgFlags>>"%hl%"
echo HKLM:\%scc%\Lsa,RunAsPPL>>"%hl%"
echo HKLM:\%scc%\Lsa,RunAsPPLBoot>>"%hl%"
echo HKLM:\%scc%\SafeBoot\Minimal\Win%df%>>"%hl%"
echo HKLM:\%scc%\SafeBoot\Minimal\Win%df%_off>>"%hl%"
echo HKLM:\%scc%\Ubpm,CriticalMaintenance_%df%erCleanup>>"%hl%"
echo HKLM:\%scc%\Ubpm,CriticalMaintenance_%df%erVerification>>"%hl%"
echo HKLM:\%scc%\WMI\Autologger\%df%erApiLogger,Start>>"%hl%"
echo HKLM:\%scc%\WMI\Autologger\%df%erAuditLogger,Start>>"%hl%"
echo HKLM:\%sccd%\Capabilities>>"%hl%"
echo HKLM:\%sccd%\Scenarios\KernelShadowStacks,AuditMode%el%d>>"%hl%"
echo HKLM:\%sccd%\Scenarios\KernelShadowStacks,%el%d>>"%hl%"
echo HKLM:\%sccd%\Scenarios\KernelShadowStacks,Was%el%dBy>>"%hl%"
echo HKLM:\%sccd%\Scenarios\KeyGuard\Status>>"%hl%"
echo HKLM:\%sccd%\Scenarios\SystemGuard>>"%hl%"
echo HKLM:\%sccd%\Scenarios\HypervisorEnforcedPagingTranslation>>"%hl%"
echo HKLM:\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}>>"%hl%"
echo HKLM:\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\InProcServer32>>"%hl%"
echo HKLM:\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\LocalServer32>>"%hl%"
echo HKLM:\%scl%\exefile\shell\open,No%ss%>>"%hl%"
echo HKLM:\%scl%\exefile\shell\runas,No%ss%>>"%hl%"
echo HKLM:\%scl%\exefile\shell\runasuser,No%ss%>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\InProcServer32>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\LocalServer32>>"%hl%"
echo HKLM:\%scs%\AppID,Start>>"%hl%"
echo HKLM:\%scs%\AppID,DependOnService>>"%hl%"
echo HKLM:\%scs%\AppIDSvc,Start>>"%hl%"
echo HKLM:\%scs%\AppIDSvc,DependOnService>>"%hl%"
echo HKLM:\%scs%\applockerfltr,Start>>"%hl%"
echo HKLM:\%scs%\applockerfltr,DependOnService>>"%hl%"
echo HKLM:\%scs%\KslD,Start>>"%hl%"
echo HKLM:\%scs%\KslD,DependOnService>>"%hl%"
echo HKLM:\%scs%\MDCoreSvc,Start>>"%hl%"
echo HKLM:\%scs%\MDCoreSvc,DependOnService>>"%hl%"
echo HKLM:\%scs%\MsSecCore,Start>>"%hl%"
echo HKLM:\%scs%\MsSecCore,DependOnService>>"%hl%"
echo HKLM:\%scs%\MsSecFlt,Start>>"%hl%"
echo HKLM:\%scs%\MsSecFlt,DependOnService>>"%hl%"
echo HKLM:\%scs%\MsSecWfp,Start>>"%hl%"
echo HKLM:\%scs%\MsSecWfp,DependOnService>>"%hl%"
echo HKLM:\%scs%\SecurityHealthService,Start>>"%hl%"
echo HKLM:\%scs%\SecurityHealthService,DependOnService>>"%hl%"
echo HKLM:\%scs%\Sense,Start>>"%hl%"
echo HKLM:\%scs%\Sense,DependOnService>>"%hl%"
echo HKLM:\%scs%\SgrmAgent,Start>>"%hl%"
echo HKLM:\%scs%\SgrmAgent,DependOnService>>"%hl%"
echo HKLM:\%scs%\SgrmBroker,Start>>"%hl%"
echo HKLM:\%scs%\SgrmBroker,DependOnService>>"%hl%"
echo HKLM:\%scs%\WdBoot,Start>>"%hl%"
echo HKLM:\%scs%\WdBoot,Group>>"%hl%"
echo HKLM:\%scs%\WdBoot,ImagePath>>"%hl%"
echo HKLM:\%scs%\WdBoot,DependOnService>>"%hl%"
echo HKLM:\%scs%\WdDevFlt,Start>>"%hl%"
echo HKLM:\%scs%\WdDevFlt,DependOnService>>"%hl%"
echo HKLM:\%scs%\WdFilter,Start>>"%hl%"
echo HKLM:\%scs%\WdFilter,ImagePath>>"%hl%"
echo HKLM:\%scs%\WdFilter,DependOnService>>"%hl%"
echo HKLM:\%scs%\WdFilter\Instances\WdFilter Instance,Altitude>>"%hl%"
echo HKLM:\%scs%\WdNisDrv,Start>>"%hl%"
echo HKLM:\%scs%\WdNisDrv,DependOnService>>"%hl%"
echo HKLM:\%scs%\WdAiNisDrv,Start>>"%hl%"
echo HKLM:\%scs%\WdAiNisDrv,DependOnService>>"%hl%"
echo HKLM:\%scs%\WdNisSvc,Start>>"%hl%"
echo HKLM:\%scs%\WdNisSvc,DependOnService>>"%hl%"
echo HKLM:\%scs%\webthreatdefsvc,Start>>"%hl%"
echo HKLM:\%scs%\webthreatdefsvc,DependOnService>>"%hl%"
echo HKLM:\%scs%\webthreatdefusersvc,Start>>"%hl%"
echo HKLM:\%scs%\webthreatdefusersvc,DependOnService>>"%hl%"
echo HKLM:\%scs%\Win%df%,Start>>"%hl%"
echo HKLM:\%scs%\Win%df%,DependOnService>>"%hl%"
echo HKLM:\%scs%\Win%df%,TamperProtection>>"%hl%"
echo HKLM:\%scs%\wscsvc,Start>>"%hl%"
echo HKLM:\%scs%\wscsvc,DependOnService>>"%hl%"
echo HKLM:\%scs%\wtd,Start>>"%hl%"
echo HKLM:\%scs%\wtd,DependOnService>>"%hl%"
echo HKLM:\%scs%\wesp,Start>>"%hl%"
echo HKLM:\%scs%\wesp,DependOnService>>"%hl%"
echo HKLM:\%scs%\wespelam,Start>>"%hl%"
echo HKLM:\%scs%\wespelam,DependOnService>>"%hl%"
echo HKLM:\%smw% NT\%cv%\Svchost,WebThreatDefense>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,WebThreatDefSvc_Allow_In>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,WebThreatDefSvc_Allow_Out>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,WebThreatDefSvc_Block_In>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,WebThreatDefSvc_Block_Out>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,Windows%df%er-1>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,Windows%df%er-2>>"%hl%"
echo HKLM:\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System,Windows%df%er-3>>"%hl%"
echo HKLM:\%ah%,%el%WebContentEvaluation>>"%hl%"
echo HKLM:\%smw%\%cv%\Explorer,%ss%%el%d>>"%hl%"
echo HKLM:\%smw%\%cv%\Explorer,Aic%el%d>>"%hl%"
echo HKLM:\%smw%\%cv%\Explorer\StartupApproved\Run,SecurityHealth>>"%hl%"
echo HKLM:\%ntf%,%el%d>>"%hl%"
echo HKLM:\%smw%\%cv%\Policies\Explorer,SettingsPageVisibility>>"%hl%"
echo HKLM:\%smw%\%cv%\Policies\System\Audit,ProcessCreationIncludeCmdLine_%el%d>>"%hl%"
echo HKLM:\%smw%\%cv%\Run,SecurityHealth>>"%hl%"
echo HKLM:\%smw%\%cv%\Run\Autoruns%dl%d,SecurityHealth>>"%hl%"
echo HKLM:\%smw%\%cv%\Explorer\VolumeCaches\%wd%>>"%hl%"
echo HKLM:\%smw%\%cv%\Shell Extensions\Approved,{09A47860-11B0-4DA5-AFA5-26D86198A780}>>"%hl%"
echo HKLM:\%smw%\%cv%\Shell Extensions\Blocked,{09A47860-11B0-4DA5-AFA5-26D86198A780}>>"%hl%"
echo HKLM:\%wtds%\Components>>"%hl%"
echo HKLM:\%wtds%\FeatureFlags>>"%hl%"
echo HKLM:\%smw%\Edge,%ss%%el%d>>"%hl%"
echo HKLM:\%smw%\Edge,PreventOverride>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\MicrosoftEdge\PhishingFilter,%el%dV9>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\MicrosoftEdge\PhishingFilter,PreventOverrideAppRepUnknown>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\MicrosoftEdge\PhishingFilter>>"%hl%"
echo HKLM:\%smw%\MRT,DontOfferThroughWUAU>>"%hl%"
echo HKLM:\%smw%\MRT,DontReportInfectionInformation>>"%hl%"
echo HKLM:\%smwci%\%df%erbootstrapper.exe>>"%hl%"
echo HKLM:\%smwci%\%ss%.exe>>"%hl%"
echo HKLM:\%smwci%\ConfigSecurityPolicy.exe>>"%hl%"
echo HKLM:\%smwci%\DlpUserAgent.exe>>"%hl%"
echo HKLM:\%smwci%\LSASS.exe>>"%hl%"
echo HKLM:\%smwci%\Mp%df%erCoreService.exe>>"%hl%"
echo HKLM:\%smwci%\mpam-d.exe>>"%hl%"
echo HKLM:\%smwci%\mpam-fe.exe>>"%hl%"
echo HKLM:\%smwci%\mpam-fe_bd.exe>>"%hl%"
echo HKLM:\%smwci%\mpas-d.exe>>"%hl%"
echo HKLM:\%smwci%\mpas-fe.exe>>"%hl%"
echo HKLM:\%smwci%\mpas-fe_bd.exe>>"%hl%"
echo HKLM:\%smwci%\mpav-d.exe>>"%hl%"
echo HKLM:\%smwci%\mpav-fe.exe>>"%hl%"
echo HKLM:\%smwci%\mpav-fe_bd.exe>>"%hl%"
echo HKLM:\%smwci%\UpdatePlatform.amd64fre.exe>>"%hl%"
echo HKLM:\%smwci%\MpCmdRun.exe>>"%hl%"
echo HKLM:\%smwci%\MpCopyAccelerator.exe>>"%hl%"
echo HKLM:\%smwci%\MpDlpCmd.exe>>"%hl%"
echo HKLM:\%smwci%\MpDlpService.exe>>"%hl%"
echo HKLM:\%smwci%\mpextms.exe>>"%hl%"
echo HKLM:\%smwci%\MpSigStub.exe>>"%hl%"
echo HKLM:\%smwci%\MRT.exe>>"%hl%"
echo HKLM:\%smwci%\MsMpEng.exe>>"%hl%"
echo HKLM:\%smwci%\MsMpEngCP.exe>>"%hl%"
echo HKLM:\%smwci%\MsSense.exe>>"%hl%"
echo HKLM:\%smwci%\NisSrv.exe>>"%hl%"
echo HKLM:\%smwci%\OfflineScannerShell.exe>>"%hl%"
echo HKLM:\%smwci%\SecureKernel.exe>>"%hl%"
echo HKLM:\%smwci%\SecurityHealthHost.exe>>"%hl%"
echo HKLM:\%smwci%\SecurityHealthService.exe>>"%hl%"
echo HKLM:\%smwci%\SecurityHealthSystray.exe>>"%hl%"
echo HKLM:\%smwci%\SenseAP.exe>>"%hl%"
echo HKLM:\%smwci%\SenseAPToast.exe>>"%hl%"
echo HKLM:\%smwci%\SenseCM.exe>>"%hl%"
echo HKLM:\%smwci%\SenseGPParser.exe>>"%hl%"
echo HKLM:\%smwci%\SenseIdentity.exe>>"%hl%"
echo HKLM:\%smwci%\SenseImdsCollector.exe>>"%hl%"
echo HKLM:\%smwci%\SenseIR.exe>>"%hl%"
echo HKLM:\%smwci%\SenseNdr.exe>>"%hl%"
echo HKLM:\%smwci%\SenseSampleUploader.exe>>"%hl%"
echo HKLM:\%smwci%\SenseTVM.exe>>"%hl%"
echo HKLM:\%smwci%\SenseCE.exe>>"%hl%"
echo HKLM:\%smwci%\SenseCncProxy.exe>>"%hl%"
echo HKLM:\%smwci%\SgrmBroker.exe>>"%hl%"
echo HKLM:\%smwci%\SecurityHealthSetup.exe>>"%hl%"
echo HKLM:\%smwci%\CHXSmartScreen.exe>>"%hl%"
echo HKLM:\%smwci%\%df%erAiPlatformHost.exe>>"%hl%"
echo HKLM:\%smwci%\%df%erAgentScan.exe>>"%hl%"
echo HKLM:\%smwci%\%df%erSessionHelper.exe>>"%hl%"
echo HKLM:\%smwci%\MdOdrMcpFilter.exe>>"%hl%"
echo HKLM:\%smwd% Security Center\Device security,UILockdown>>"%hl%"
echo HKLM:\%smwd% Security Center\Notifications,%dl%EnhancedNotifications>>"%hl%"
echo HKLM:\%smwd% Security Center\Virus and threat protection,FilesBlockedNotification%dl%d>>"%hl%"
echo HKLM:\%smwd% Security Center\Virus and threat protection,NoActionNotification%dl%d>>"%hl%"
echo HKLM:\%smwd% Security Center\Virus and threat protection,SummaryNotification%dl%d>>"%hl%"
echo HKLM:\%smwd%,%dl%AntiSpyware>>"%hl%"
echo HKLM:\%smwd%,%dl%AntiVirus>>"%hl%"
echo HKLM:\%smwd%,HybridMode%el%d>>"%hl%"
echo HKLM:\%smwd%,IsServiceRunning>>"%hl%"
echo HKLM:\%smwd%,ProductStatus>>"%hl%"
echo HKLM:\%smwd%,ProductType>>"%hl%"
echo HKLM:\%smwd%,PUAProtection>>"%hl%"
echo HKLM:\%smwd%,SmartLockerMode>>"%hl%"
echo HKLM:\%smwd%,VerifiedAndReputableTrustMode%el%d>>"%hl%"
echo HKLM:\%smwd%,SacLearningModeSwitch>>"%hl%"
echo HKLM:\%wdeg%\ASR,%el%ASRConsumers>>"%hl%"
echo HKLM:\%wdeg%\ASR\Rules>>"%hl%"
echo HKLM:\%wdeg%\Controlled Folder Access,%el%ControlledFolderAccess>>"%hl%"
echo HKLM:\%wdeg%\Network Protection,%el%NetworkProtection>>"%hl%"
echo HKLM:\%smwd%\CoreService,%dl%CoreService1DSTelemetry>>"%hl%"
echo HKLM:\%smwd%\CoreService,%dl%CoreServiceECSIntegration>>"%hl%"
echo HKLM:\%smwd%\CoreService,Md%dl%ResController>>"%hl%"
echo HKLM:\%smwd%\CoreService,Md%el%CoreSvcRemediation>>"%hl%"
echo HKLM:\%smwd%\Device Control,WddState>>"%hl%"
echo HKLM:\%smwd%\Features,%el%CACS>>"%hl%"
echo HKLM:\%smwd%\Features,%el%WdAiNiDrv>>"%hl%"
echo HKLM:\%smwd%\Features,Protection>>"%hl%"
echo HKLM:\%smwd%\Features,TamperProtection>>"%hl%"
echo HKLM:\%smwd%\Features,TamperProtectionSource>>"%hl%"
echo HKLM:\%smwd%\Features,MpPlatformKillbitsFromEngine>>"%hl%"
echo HKLM:\%smwd%\Features,MpCapability>>"%hl%"
echo HKLM:\%ecs%,%el%AdsSymlinkMitigation_MpRamp>>"%hl%"
echo HKLM:\%ecs%,%el%BmProcessInfoMetastoreMaintenance_MpRamp>>"%hl%"
echo HKLM:\%ecs%,%el%CIWorkaroundOnCFA%el%d_MpRamp>>"%hl%"
echo HKLM:\%ecs%,Md%dl%ResController>>"%hl%"
echo HKLM:\%ecs%,Mp%dl%PropBagNotification>>"%hl%"
echo HKLM:\%ecs%,Mp%dl%ResourceMonitoring>>"%hl%"
echo HKLM:\%ecs%,Mp%el%NoMetaStoreProcessInfoContainer>>"%hl%"
echo HKLM:\%ecs%,Mp%el%PurgeHipsCache>>"%hl%"
echo HKLM:\%ecs%,MpFC_AdvertiseLogonMinutesFeature>>"%hl%"
echo HKLM:\%ecs%,MpFC_%el%CommonMetricsEvents>>"%hl%"
echo HKLM:\%ecs%,MpFC_%el%ImpersonationOnNetworkResourceScan>>"%hl%"
echo HKLM:\%ecs%,MpFC_%el%PersistedScanV2>>"%hl%"
echo HKLM:\%ecs%,MpFC_Kernel_%el%FolderGuardOnPostCreate>>"%hl%"
echo HKLM:\%ecs%,MpFC_Kernel_SystemIoRequestWorkOnBehalfOf>>"%hl%"
echo HKLM:\%ecs%,MpFC_Md%dl%1ds>>"%hl%"
echo HKLM:\%ecs%,MpFC_Md%el%CoreService>>"%hl%"
echo HKLM:\%ecs%,MpFC_Rtp%el%%df%erConfigMonitoring>>"%hl%"
echo HKLM:\%ecs%,MpForceDllHostScanExeOnOpen>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%AsyncScanOnOpen>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%RealtimeMonitoring>>"%hl%"
echo HKLM:\%smwd%\%rtp%,Dpa%dl%d>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%ArchiveScanning>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%EmailScanning>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%RemovableDriveScanning>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%ScanningMappedNetworkDrivesForFullScan>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%ScanningNetworkFiles>>"%hl%"
echo HKLM:\%smwd%\Scan,AvgCPULoadFactor>>"%hl%"
echo HKLM:\%smwd%\Scan,LowCpuPriority>>"%hl%"
echo HKLM:\%smwd%\Signature Updates,%dl%DefaultSigs>>"%hl%"
echo HKLM:\%smwd%\Spynet,MAPSconcurrency>>"%hl%"
echo HKLM:\%smwd%\Spynet,SpyNetReporting>>"%hl%"
echo HKLM:\%smwd%\Spynet,SpyNetReportingLocation>>"%hl%"
echo HKLM:\%smwd%\Spynet,SubmitSamplesConsent>>"%hl%"
echo HKLM:\%smwd%\Threats\ThreatIDDefaultAction>>"%hl%"
echo HKLM:\%smwd%\Threats\ThreatSeverityDefaultAction>>"%hl%"
echo HKLM:\%smwd%\Threats\ThreatTypeDefaultAction>>"%hl%"
echo HKLM:\%spm%\Edge,PreventOverride>>"%hl%"
echo HKLM:\%spm%\Edge,%ss%%el%d>>"%hl%"
echo HKLM:\%spm%\MicrosoftEdge\PhishingFilter,%el%dV9>>"%hl%"
echo HKLM:\%spm%\MicrosoftEdge\PhishingFilter,PreventOverride>>"%hl%"
echo HKLM:\%spm%\MicrosoftEdge\PhishingFilter,PreventOverrideAppRepUnknown>>"%hl%"
echo HKLM:\%spm%\MRT,DontOfferThroughWUAU>>"%hl%"
echo HKLM:\%spm%\MRT,DontReportInfectionInformation>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,ConfigCIPolicyFilePath>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,ConfigureKernelShadowStacksLaunch>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,ConfigureSystemGuardLaunch>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,DeployConfigCIPolicy>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,%el%VirtualizationBasedSecurity>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,HVCIMATRequired>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,HypervisorEnforcedCodeIntegrity>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,LsaCfgFlags>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,MachineIdentityIsolation>>"%hl%"
echo HKLM:\%spm%\Windows\DeviceGuard,RequirePlatformSecurityFeatures>>"%hl%"
echo HKLM:\%spm%\Windows\System,%el%%ss%>>"%hl%"
echo HKLM:\%spm%\Windows\System,RunAsPPL>>"%hl%"
echo HKLM:\%spm%\Windows\WTDS\Components,CaptureThreatWindow>>"%hl%"
echo HKLM:\%spm%\Windows\WTDS\Components,NotifyMalicious>>"%hl%"
echo HKLM:\%spm%\Windows\WTDS\Components,NotifyPasswordReuse>>"%hl%"
echo HKLM:\%spm%\Windows\WTDS\Components,NotifyUnsafeApp>>"%hl%"
echo HKLM:\%spm%\Windows\WTDS\Components,Service%el%d>>"%hl%"
echo HKLM:\%wsc%\Account protection,UILockdown>>"%hl%"
echo HKLM:\%wsc%\App and Browser protection,DisallowExploitProtectionOverride>>"%hl%"
echo HKLM:\%wsc%\App and Browser protection,UILockdown>>"%hl%"
echo HKLM:\%wsc%\Device performance and health,UILockdown>>"%hl%"
echo HKLM:\%wsc%\Device security,UILockdown>>"%hl%"
echo HKLM:\%wsc%\Family options,UILockdown>>"%hl%"
echo HKLM:\%wsc%\Firewall and network protection,UILockdown>>"%hl%"
echo HKLM:\%wsc%\Notifications,%dl%Notifications>>"%hl%"
echo HKLM:\%wsc%\Systray,HideSystray>>"%hl%"
echo HKLM:\%wsc%\Virus and threat protection,UILockdown>>"%hl%"
echo HKLM:\%spmwd%,%dl%AntiSpyware>>"%hl%"
echo HKLM:\%spmwd%,%dl%AntiVirus>>"%hl%"
echo HKLM:\%spmwd%,%dl%LocalAdminMerge>>"%hl%"
echo HKLM:\%spmwd%,%dl%RoutinelyTakingAction>>"%hl%"
echo HKLM:\%spmwd%,AllowFastServiceStartup>>"%hl%"
echo HKLM:\%spmwd%,PUAProtection>>"%hl%"
echo HKLM:\%spmwd%,RandomizeScheduleTaskTimes>>"%hl%"
echo HKLM:\%spmwd%,ServiceKeepAlive>>"%hl%"
echo HKLM:\%spmwd%\%ss%,ConfigureAppInstallControl>>"%hl%"
echo HKLM:\%spmwd%\%ss%,ConfigureAppInstallControl%el%d>>"%hl%"
echo HKLM:\%spweg%\ASR,ExploitGuard_ASR_ASROnlyPerRuleExclusions>>"%hl%"
echo HKLM:\%spweg%\ASR,ExploitGuard_ASR_Rules>>"%hl%"
echo HKLM:\%spweg%\Controlled Folder Access,%el%ControlledFolderAccess>>"%hl%"
echo HKLM:\%spweg%\Network Protection,AllowNetworkProtectionOnWinServer>>"%hl%"
echo HKLM:\%spweg%\Network Protection,%el%NetworkProtection>>"%hl%"
echo HKLM:\%spmwd%\Device Control,DefaultEnforcement>>"%hl%"
echo HKLM:\%spmwd%\Exclusions,%dl%AutoExclusions>>"%hl%"
echo HKLM:\%spmwd%\Exclusions,HideExclusionsFromLocalAdmins>>"%hl%"
echo HKLM:\%spmwd%\Exclusions,HideExclusionsFromLocalUsers>>"%hl%"
echo HKLM:\%spmwd%\Features,DeviceControl%el%d>>"%hl%"
echo HKLM:\%spmwd%\Features,PassiveRemediation>>"%hl%"
echo HKLM:\%spmwd%\Features,TDTFeature%el%d>>"%hl%"
echo HKLM:\%spmwd%\MpEngine,%dl%GradualRelease>>"%hl%"
echo HKLM:\%spmwd%\MpEngine,%el%FileHashComputation>>"%hl%"
echo HKLM:\%spmwd%\MpEngine,MpBafsExtendedTimeout>>"%hl%"
echo HKLM:\%spmwd%\MpEngine,MpCloudBlockLevel>>"%hl%"
echo HKLM:\%spmwd%\MpEngine,Mp%el%Pus>>"%hl%"
echo HKLM:\%spmwd%\NIS,%dl%DatagramProcessing>>"%hl%"
echo HKLM:\%spmwd%\NIS,%dl%ProtocolRecognition>>"%hl%"
echo HKLM:\%spmwd%\NIS,AllowSwitchToAsyncInspection>>"%hl%"
echo HKLM:\%spmwd%\NIS,%el%ConvertWarnToBlock>>"%hl%"
echo HKLM:\%spmwd%\NIS\Consumers\IPS,%dl%ProtocolRecognition>>"%hl%"
echo HKLM:\%spmwd%\NIS\Consumers\IPS,%dl%SignatureRetirement>>"%hl%"
echo HKLM:\%spmwd%\NIS\Consumers\IPS,ThrottleDetectionEventsRate>>"%hl%"
echo HKLM:\%spmp%,AllowArchiveScanning>>"%hl%"
echo HKLM:\%spmp%,AllowBehaviorMonitoring>>"%hl%"
echo HKLM:\%spmp%,AllowCloudProtection>>"%hl%"
echo HKLM:\%spmp%,AllowDatagramProcessingOnWinServer>>"%hl%"
echo HKLM:\%spmp%,AllowEmailScanning>>"%hl%"
echo HKLM:\%spmp%,AllowFullScanOnMappedNetworkDrives>>"%hl%"
echo HKLM:\%spmp%,AllowFullScanRemovableDriveScanning>>"%hl%"
echo HKLM:\%spmp%,AllowIOAVProtection>>"%hl%"
echo HKLM:\%spmp%,AllowIntrusionPreventionSystem>>"%hl%"
echo HKLM:\%spmp%,AllowNetworkProtectionDownLevel>>"%hl%"
echo HKLM:\%spmp%,AllowNetworkProtectionOnWinServer>>"%hl%"
echo HKLM:\%spmp%,AllowOnAccessProtection>>"%hl%"
echo HKLM:\%spmp%,AllowRealtimeMonitoring>>"%hl%"
echo HKLM:\%spmp%,AllowScanningNetworkFiles>>"%hl%"
echo HKLM:\%spmp%,AllowScriptScanning>>"%hl%"
echo HKLM:\%spmp%,AllowUserUIAccess>>"%hl%"
echo HKLM:\%spmp%,ASRRules>>"%hl%"
echo HKLM:\%spmp%,AvgCPULoadFactor>>"%hl%"
echo HKLM:\%spmp%,CheckForSignaturesBeforeRunningScan>>"%hl%"
echo HKLM:\%spmp%,CloudBlockLevel>>"%hl%"
echo HKLM:\%spmp%,CloudExtendedTimeout>>"%hl%"
echo HKLM:\%spmp%,DaysToRetainCleanedMalware>>"%hl%"
echo HKLM:\%spmp%,%dl%CatchupFullScan>>"%hl%"
echo HKLM:\%spmp%,%dl%CatchupQuickScan>>"%hl%"
echo HKLM:\%spmp%,%dl%LocalAdminMerge>>"%hl%"
echo HKLM:\%spmp%,%el%ControlledFolderAccess>>"%hl%"
echo HKLM:\%spmp%,%el%LowCPUPriority>>"%hl%"
echo HKLM:\%spmp%,%el%NetworkProtection>>"%hl%"
echo HKLM:\%spmp%,PUAProtection>>"%hl%"
echo HKLM:\%spmp%,RealTimeScanDirection>>"%hl%"
echo HKLM:\%spmp%,ScanParameter>>"%hl%"
echo HKLM:\%spmp%,ScheduleQuickScanTime>>"%hl%"
echo HKLM:\%spmp%,ScheduleScanDay>>"%hl%"
echo HKLM:\%spmp%,ScheduleScanTime>>"%hl%"
echo HKLM:\%spmp%,SecurityIntelligenceLocation>>"%hl%"
echo HKLM:\%spmp%,SignatureUpdateFallbackOrder>>"%hl%"
echo HKLM:\%spmp%,SignatureUpdateFileSharesSources>>"%hl%"
echo HKLM:\%spmp%,SignatureUpdateInterval>>"%hl%"
echo HKLM:\%spmp%,SubmitSamplesConsent>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%AsyncScanOnOpen>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%BehaviorMonitoring>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%InformationProtectionControl>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%IntrusionPreventionSystem>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%IOAVProtection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%OnAccessProtection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%RawWriteNotification>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%RealtimeMonitoring>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%ScanOnRealtime%el%>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%ScriptScanning>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,IOAVMaxSize>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,LocalSettingOverride%dl%BehaviorMonitoring>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,LocalSettingOverride%dl%IntrusionPreventionSystem>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,LocalSettingOverride%dl%IOAVProtection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,LocalSettingOverride%dl%OnAccessProtection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,LocalSettingOverride%dl%RealtimeMonitoring>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,LocalSettingOverrideRealtimeScanDirection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,Oobe%el%RtpAndSigUpdate>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,RealtimeScanDirection>>"%hl%"
echo HKLM:\%spmwd%\Remediation\Behavioral Network Blocks\Brute Force Protection,BruteForceProtectionConfiguredState>>"%hl%"
echo HKLM:\%spmwd%\Remediation\Behavioral Network Blocks\Remote Encryption Protection,RemoteEncryptionProtectionConfiguredState>>"%hl%"
echo HKLM:\%spmwd%\Reporting,%dl%EnhancedNotifications>>"%hl%"
echo HKLM:\%spmwd%\Reporting,%dl%GenericRePorts>>"%hl%"
echo HKLM:\%spmwd%\Reporting,%el%DynamicSignatureDroppedEventReporting>>"%hl%"
echo HKLM:\%spmwd%\Reporting,WppTracingComponents>>"%hl%"
echo HKLM:\%spmwd%\Reporting,WppTracingLevel>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%ArchiveScanning>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%CatchupFullScan>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%CatchupQuickScan>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%EmailScanning>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%Heuristics>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%PackedExeScanning>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%RemovableDriveScanning>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%ReparsePointScanning>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%RestorePoint>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%ScanningMappedNetworkDrivesForFullScan>>"%hl%"
echo HKLM:\%spmwd%\Scan,%dl%ScanningNetworkFiles>>"%hl%"
echo HKLM:\%spmwd%\Scan,AllowPause>>"%hl%"
echo HKLM:\%spmwd%\Scan,ArchiveMaxDepth>>"%hl%"
echo HKLM:\%spmwd%\Scan,ArchiveMaxSize>>"%hl%"
echo HKLM:\%spmwd%\Scan,AvgCPULoadFactor>>"%hl%"
echo HKLM:\%spmwd%\Scan,CheckForSignaturesBeforeRunningScan>>"%hl%"
echo HKLM:\%spmwd%\Scan,LocalSettingOverrideAvgCPULoadFactor>>"%hl%"
echo HKLM:\%spmwd%\Scan,LocalSettingOverrideScanParameters>>"%hl%"
echo HKLM:\%spmwd%\Scan,LocalSettingOverrideScheduleDay>>"%hl%"
echo HKLM:\%spmwd%\Scan,LocalSettingOverrideScheduleQuickScanTime>>"%hl%"
echo HKLM:\%spmwd%\Scan,LocalSettingOverrideScheduleTime>>"%hl%"
echo HKLM:\%spmwd%\Scan,LowCpuPriority>>"%hl%"
echo HKLM:\%spmwd%\Scan,QuickScanIncludeExclusions>>"%hl%"
echo HKLM:\%spmwd%\Scan,ScanOnlyIfIdle>>"%hl%"
echo HKLM:\%spmwd%\Scan,ThrottleForScheduledScanOnly>>"%hl%"
echo HKLM:\%spmwd%\Quarantine,PurgeItemsAfterDelay>>"%hl%"
echo HKLM:\%spmwd%\Quarantine,LocalSettingOverridePurgeItemsAfterDelay>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,%dl%ScanOnUpdate>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,%dl%ScheduledSignatureUpdateOnBattery>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,%dl%UpdateOnStartupWithoutEngine>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,ForceUpdateFromMU>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,MeteredConnectionUpdates>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,RealtimeSignatureDelivery>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,ScheduleTime>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,SharedSignatureRootUpdateAtScheduledTimeOnly>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,Signature%dl%Notification>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,SignatureUpdateCatchupInterval>>"%hl%"
echo HKLM:\%spmwd%\Signature Updates,UpdateOnStartUp>>"%hl%"
echo HKLM:\%spmwd%\Spynet,%dl%BlockAtFirstSeen>>"%hl%"
echo HKLM:\%spmwd%\Spynet,LocalSettingOverrideSpynetReporting>>"%hl%"
echo HKLM:\%spmwd%\Spynet,SpynetReporting>>"%hl%"
echo HKLM:\%spmwd%\Spynet,SubmitSamplesConsent>>"%hl%"
echo HKLM:\%spmwd%\UX Configuration,Notification_Suppress>>"%hl%"
echo HKLM:\%spmwd%\UX Configuration,SuppressRebootNotification>>"%hl%"
echo HKLM:\%spmwd%\UX Configuration,UILockdown>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\RemovalTools\MpGears,HeartbeatTrackingIndex>>"%hl%"
echo HKLM:\System\CurrentControlSet\Policies\EarlyLaunch,DriverLoadPolicy>>"%hl%"
echo HKLM:\%evc%AppID/Operational>>"%hl%"
echo HKLM:\%evc%AppLocker/EXE and DLL>>"%hl%"
echo HKLM:\%evc%AppLocker/MSI and Script>>"%hl%"
echo HKLM:\%evc%AppLocker/Packaged app-Deployment>>"%hl%"
echo HKLM:\%evc%AppLocker/Packaged app-Execution>>"%hl%"
echo HKLM:\%evc%CodeIntegrity/Operational>>"%hl%"
echo HKLM:\%evc%DeviceGuard/Operational>>"%hl%"
echo HKLM:\%evc%Security-Adminless/Operational>>"%hl%"
echo HKLM:\%evc%Security-Audit-Configuration-Client/Operational>>"%hl%"
echo HKLM:\%evc%Security-EnterpriseData-FileRevocationManager/Operational>>"%hl%"
echo HKLM:\%evc%Security-Isolation-BrokeringFileSystem/Operational>>"%hl%"
echo HKLM:\%evc%Security-LessPrivilegedAppContainer/Operational>>"%hl%"
echo HKLM:\%evc%Security-Mitigations/KernelMode>>"%hl%"
echo HKLM:\%evc%Security-Mitigations/UserMode>>"%hl%"
echo HKLM:\%evc%Security-Netlogon/Operational>>"%hl%"
echo HKLM:\%evc%Security-SPP-UX-GenuineCenter-Logging/Operational>>"%hl%"
echo HKLM:\%evc%Security-SPP-UX-Notifications/ActionCenter>>"%hl%"
echo HKLM:\%evc%Security-UserConsentVerifier/Audit>>"%hl%"
echo HKLM:\%evc%SecurityMitigationsBroker/Operational>>"%hl%"
echo HKLM:\%evc%SENSE/Operational>>"%hl%"
echo HKLM:\%evc%SenseIR/Operational>>"%hl%"
echo HKLM:\%evc%WDAG-PolicyEvaluator-CSP/Operational>>"%hl%"
echo HKLM:\%evc%WDAG-PolicyEvaluator-GP/Operational>>"%hl%"
echo HKLM:\%evc%%wd%/Operational>>"%hl%"
echo HKLM:\%evc%%wd%/WHC>>"%hl%"
echo HKLM:\%evc%Windows Firewall With Advanced Security/ConnectionSecurity>>"%hl%"
echo HKLM:\%smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic>>"%hl%"
echo HKLM:\%spm%\Windows\%cv%\Internet Settings\Zones\3,180F>>"%hl%"
echo HKLM:\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3,180F>>"%hl%"
echo HKLM:\%smw%Mitigation,UserPreference>>"%hl%"
echo HKLM:\%scc%\Session Manager\kernel,MitigationAuditOptions>>"%hl%"
echo HKLM:\%scc%\Session Manager\kernel,MitigationOptions>>"%hl%"
echo HKLM:\%scc%\Session Manager\kernel,KernelSEHOP%el%d>>"%hl%"
echo HKLM:\%scc%\Session Manager\kernel,%dl%ExceptionChainValidation>>"%hl%"
echo HKLM:\%scc%\SCMConfig,%el%SvchostMitigationPolicy>>"%hl%"
echo HKLM:\%smpd%,AllowArchiveScanning>>"%hl%"
echo HKLM:\%smpd%,AllowBehaviorMonitoring>>"%hl%"
echo HKLM:\%smpd%,AllowCloudProtection>>"%hl%"
echo HKLM:\%smpd%,AllowEmailScanning>>"%hl%"
echo HKLM:\%smpd%,AllowFullScanOnMappedNetworkDrives>>"%hl%"
echo HKLM:\%smpd%,AllowFullScanRemovableDriveScanning>>"%hl%"
echo HKLM:\%smpd%,AllowIntrusionPreventionSystem>>"%hl%"
echo HKLM:\%smpd%,AllowIOAVProtection>>"%hl%"
echo HKLM:\%smpd%,AllowOnAccessProtection>>"%hl%"
echo HKLM:\%smpd%,AllowRealtimeMonitoring>>"%hl%"
echo HKLM:\%smpd%,AllowScanningNetworkFiles>>"%hl%"
echo HKLM:\%smpd%,AllowScriptScanning>>"%hl%"
echo HKLM:\%smpd%,AllowUserUIAccess>>"%hl%"
echo HKLM:\%smpd%,AttackSurfaceReductionOnlyExclusions>>"%hl%"
echo HKLM:\%smpd%,AttackSurfaceReductionRules>>"%hl%"
echo HKLM:\%smpd%,AvgCPULoadFactor>>"%hl%"
echo HKLM:\%smpd%,CheckForSignaturesBeforeRunningScan>>"%hl%"
echo HKLM:\%smpd%,CloudBlockLevel>>"%hl%"
echo HKLM:\%smpd%,CloudExtendedTimeout>>"%hl%"
echo HKLM:\%smpd%,DaysToRetainCleanedMalware>>"%hl%"
echo HKLM:\%smpd%,%dl%CatchupFullScan>>"%hl%"
echo HKLM:\%smpd%,%dl%CatchupQuickScan>>"%hl%"
echo HKLM:\%smpd%,%el%ControlledFolderAccess>>"%hl%"
echo HKLM:\%smpd%,%el%LowCPUPriority>>"%hl%"
echo HKLM:\%smpd%,%el%NetworkProtection>>"%hl%"
echo HKLM:\%smpd%,PUAProtection>>"%hl%"
echo HKLM:\%smpd%,RealTimeScanDirection>>"%hl%"
echo HKLM:\%smpd%,ScanParameter>>"%hl%"
echo HKLM:\%smpd%,ScheduleQuickScanTime>>"%hl%"
echo HKLM:\%smpd%,ScheduleScanDay>>"%hl%"
echo HKLM:\%smpd%,ScheduleScanTime>>"%hl%"
echo HKLM:\%smpd%,SignatureUpdateInterval>>"%hl%"
echo HKLM:\%smpd%,SubmitSamplesConsent>>"%hl%"
echo HKLM:\%smpd%,ThreatSeverityDefaultAction>>"%hl%"
echo HKLM:\%smps%,%dl%AccountProtectionUI>>"%hl%"
echo HKLM:\%smps%,%dl%AppBrowserUI>>"%hl%"
echo HKLM:\%smps%,%dl%ClearTpmButton>>"%hl%"
echo HKLM:\%smps%,%dl%DeviceSecurityUI>>"%hl%"
echo HKLM:\%smps%,%dl%EnhancedNotifications>>"%hl%"
echo HKLM:\%smps%,%dl%FamilyUI>>"%hl%"
echo HKLM:\%smps%,%dl%HealthUI>>"%hl%"
echo HKLM:\%smps%,%dl%NetworkUI>>"%hl%"
echo HKLM:\%smps%,%dl%Notifications>>"%hl%"
echo HKLM:\%smps%,%dl%TpmFirmwareUpdateWarning>>"%hl%"
echo HKLM:\%smps%,%dl%VirusUI>>"%hl%"
echo HKLM:\%smps%,DisallowExploitProtectionOverride>>"%hl%"
echo HKLM:\%smps%,HideRansomwareDataRecovery>>"%hl%"
echo HKLM:\%smps%,HideSecureBoot>>"%hl%"
echo HKLM:\%smps%,HideTPMTroubleshooting>>"%hl%"
echo HKLM:\%smps%,HideWindowsSecurityNotificationAreaControl>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\AMSI\Providers\{2781761E-28E0-4109-99FE-B9D127C57AFE}>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\AMSI\Providers2\{2781761E-28E0-4109-99FE-B9D127C57AFE}>>"%hl%"
echo HKLM:\SOFTWARE\Microsoft\AMSI\UacProviders\{2781761E-28E2-4109-99FE-B9D127C57AFE}>>"%hl%"
echo HKLM:\%smpm%\%ss%,%el%AppInstallControl>>"%hl%"
echo HKLM:\%smpm%\%ss%,%el%%ss%InShell>>"%hl%"
echo HKLM:\%smpm%\%ss%,PreventOverrideForFilesInShell>>"%hl%"
echo HKLM:\%wsc%\Device security,%dl%ClearTpmButton>>"%hl%"
echo HKLM:\%wsc%\Device security,%dl%TpmFirmwareUpdateWarning>>"%hl%"
echo HKLM:\%wsc%\Device security,HideSecureBoot>>"%hl%"
echo HKLM:\%wsc%\Device security,HideTPMTroubleshooting>>"%hl%"
echo HKLM:\%wsc%\Virus and threat protection,HideRansomwareRecovery>>"%hl%"
echo HKLM:\%spm%\Edge,%ss%Pua%el%d>>"%hl%"
echo HKLM:\%att%,ScanWithAntiVirus>>"%hl%"
echo HKLM:\%scl%\*\shell\Windows%df%er>>"%hl%"
echo HKLM:\%scl%\*\shell\Windows%df%er\Command>>"%hl%"
echo HKLM:\%scl%\Folder\shell\Windows%df%er>>"%hl%"
echo HKLM:\%scl%\Folder\shell\Windows%df%er\Command>>"%hl%"
echo HKLM:\%scl%\Directory\shell\Windows%df%er>>"%hl%"
echo HKLM:\%scl%\Directory\shell\Windows%df%er\Command>>"%hl%"
echo HKLM:\%scs%\ConDrv,Start>>"%hl%"
echo HKLM:\%smw%\Windows Error Reporting,%dl%d>>"%hl%"
echo HKLM:\%scc%\WMI\Autologger\SenseAuditLogger,Start>>"%hl%"
echo HKLM:\%ecs%,MpFC_%el%AiPlatform>>"%hl%"
echo HKLM:\%smwd%\Features,TDTFeature%el%d>>"%hl%"
echo HKLM:\%smwd%\%rtp%,AiAgentProtection>>"%hl%"
echo HKLM:\%smwd%\%rtp%,AiAgentNetworkInspection>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%AntiSpywareRealtimeProtection>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%BehaviorMonitoring>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%IOAVProtection>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%OnAccessProtection>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%ScriptScanning>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%IntrusionPreventionSystem>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%RawWriteNotification>>"%hl%"
echo HKLM:\%smwd%\%rtp%,%dl%ScanOnRealtime%el%>>"%hl%"
echo HKLM:\%smwd%\%rtp%,Oobe%el%RtpAndSigUpdate>>"%hl%"
echo HKLM:\%smwd%\MpEngine,MpCloudBlockLevel>>"%hl%"
echo HKLM:\%smwd%\MpEngine,MpBafsExtendedTimeout>>"%hl%"
echo HKLM:\%smwd%\MpEngine,%el%FileHashComputation>>"%hl%"
echo HKLM:\%smwd%\Spynet,%dl%BlockAtFirstSeen>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%CatchupFullScan>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%CatchupQuickScan>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%Heuristics>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%PackedExeScanning>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%ReparsePointScanning>>"%hl%"
echo HKLM:\%smwd%\Scan,%dl%RestorePoint>>"%hl%"
echo HKLM:\%smwd%\Scan,CheckForSignaturesBeforeRunningScan>>"%hl%"
echo HKLM:\%smwd%\Signature Updates,%dl%ScanOnUpdate>>"%hl%"
echo HKLM:\%smwd%\Signature Updates,%dl%ScheduledSignatureUpdateOnBattery>>"%hl%"
echo HKLM:\%smwd%\Signature Updates,%dl%UpdateOnStartupWithoutEngine>>"%hl%"
echo HKLM:\%smwd%\Quarantine,PurgeItemsAfterDelay>>"%hl%"
echo HKLM:\%smwd%\Exclusions,%dl%AutoExclusions>>"%hl%"
echo HKLM:\%wdeg%\Controlled Folder Access\ProtectedFolders>>"%hl%"
echo HKLM:\%wdeg%\Controlled Folder Access\AllowedApplications>>"%hl%"
echo HKLM:\%smwd%\UX Configuration,%dl%PrivacyMode>>"%hl%"
echo HKLM:\%smwd%\UX Configuration,AllowNonAdminFunctionality>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Microsoft\%wd%,%dl%AntiSpyware>>"%hl%"
echo HKLM:\%spmwd%,%dl%SpecialRunningModes>>"%hl%"
echo HKLM:\%spmwd%\Features,%dl%CoreService1DSTelemetry>>"%hl%"
echo HKLM:\%spmwd%\Features,%dl%CoreServiceECSIntegration>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,AiAgentProtection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,AiAgentNetworkInspection>>"%hl%"
echo HKLM:\%spmwd%\%rtp%,%dl%AntiSpywareRealtimeProtection>>"%hl%"
echo HKLM:\%spmwd%\Threats,Threats_ThreatSeverityDefaultAction>>"%hl%"
echo HKLM:\%spmwd%\Threats\ThreatSeverityDefaultAction>>"%hl%"
echo HKLM:\%spmp%,AiAgentProtection>>"%hl%"
echo HKLM:\%spmp%,AiAgentNetworkInspection>>"%hl%"
echo HKLM:\%spmp%,%dl%CoreServiceTelemetry>>"%hl%"
echo HKLM:\%spmp%,%dl%CoreServiceECSIntegration>>"%hl%"
echo HKLM:\%spmp%,%dl%CacheMaintenance>>"%hl%"
echo HKLM:\%spmp%,%dl%NetworkFileAccessTimeRestoration>>"%hl%"
echo HKLM:\%spmp%,%dl%NetworkProtectionPerfTelemetry>>"%hl%"
echo HKLM:\%spmp%,%dl%DatagramProcessing>>"%hl%"
echo HKLM:\%spmp%,%dl%DnsParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%DnsOverTcpParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%HttpParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%TlsParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%FtpParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%SmtpParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%SshParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%RdpParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%QuicParsing>>"%hl%"
echo HKLM:\%spmp%,%dl%InboundConnectionFiltering>>"%hl%"
echo HKLM:\%spmp%,%el%DnsSinkhole>>"%hl%"
echo HKLM:\%scl%\CLSID\{195B4D07-3DE2-4744-BBF2-D90121AE785B}>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{195B4D07-3DE2-4744-BBF2-D90121AE785B}>>"%hl%"
echo HKLM:\%scl%\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}>>"%hl%"
echo HKLM:\%scl%\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}\InprocServer32>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}\InprocServer32>>"%hl%"
echo HKLM:\%scl%\CLSID\{6CED0DAA-4CDE-49C9-BA3A-AE163DC3D7AF}>>"%hl%"
echo HKLM:\%scl%\CLSID\{F2102C37-90C3-450C-B3F6-92BE1693BDF2}>>"%hl%"
echo HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID\{F2102C37-90C3-450C-B3F6-92BE1693BDF2}>>"%hl%"
exit /b 

:LoadUsers
setlocal EnableDelayedExpansion
for /f "tokens=7 delims=\" %%a in ('%rq% "%plist%" 2^>nul ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-" ^| %findstr% /I /R /V "\.bak$"') do (
	set "sid=%%a"
	set hive=
	%rq% "HKU\!sid!">nul 2>&1
	if not "!errorlevel!"=="0" set hive=1
	if "!hive!"=="1" set "sidpath="
	if "!hive!"=="1" for /f "tokens=2,*" %%b in ('%rq% "%plist%\!sid!" /v ProfileImagePath 2^>nul') do set "sidpath=%%c"
	if "!hive!"=="1" if defined sidpath call set "sidpath=%%sidpath%%"
	if "!hive!"=="1" if defined sidpath %rl% "HKU\!sid!" "!sidpath!\NTUSER.DAT">nul 2>&1 && (
		echo. !LoadedUsers! | %find% " !sid! ">nul 2>&1 || set "LoadedUsers=!LoadedUsers! !sid!"
	)
)
%rq% "HKU\DefaultUser">nul 2>&1
if not "!errorlevel!"=="0" if exist "%sys%:\Users\Default\NTUSER.DAT" (
	%rl% "HKU\DefaultUser" "%sys%:\Users\Default\NTUSER.DAT">nul 2>&1 && (
		echo. !LoadedUsers! | %find% " DefaultUser ">nul 2>&1 || set "LoadedUsers=!LoadedUsers! DefaultUser"
	)
)
if defined LoadedUsers (for /f "tokens=*" %%L in ("!LoadedUsers!") do (endlocal & set "LoadedUsers=%%L")) else (endlocal)
exit /b

:UnloadUsers
%ifNdef% LoadedUsers exit /b
for %%a in (%LoadedUsers%) do %ru% "HKU\%%a">nul 2>&1
set "LoadedUsers="
exit /b

:WorkUsers
%msg% "Applying settings for users..." "Применение настроек для пользователей..."
for /f "tokens=7 delims=\" %%a in ('%rq% "%plist%" 2^>nul ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-" ^| %findstr% /I /R /V "\.bak$"') do (
	%ifdef% Policies call :PoliciesHKU %%a
	%ifdef% Registry call :RegistryHKU %%a
)
%rq% "HKU\DefaultUser">nul 2>&1 && (
	%ifdef% Policies call :PoliciesHKU DefaultUser
	%ifdef% Registry call :RegistryHKU DefaultUser
)
exit /b

:UserPolList
setlocal
%ifdef% ForRestore set NotDisableSecHealth=
echo %att%;SaveZoneInformation;DWORD;^1>"%up%"
echo %att%;HideZoneInfoOnProperties;DWORD;^1>>"%up%"
echo %att%;ScanWithAntiVirus;DWORD;^1>>"%up%"
echo %smw%\%cv%\Policies\Associations;DefaultFileTypeRisk;DWORD;615^2>>"%up%"
echo %spm%\Edge;%ss%%el%d;DWORD;^0>>"%up%"
echo %spm%\Edge;%ss%Pua%el%d;DWORD;^0>>"%up%"
echo %spm%\Edge;PreventOverride;DWORD;^0>>"%up%"
echo %spm%\Windows\%cv%\Internet Settings\Zones\3;180F;DWORD;^0>>"%up%"
echo %spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3;180F;DWORD;^0>>"%up%"
%ifNdef% ForRestore %ifNdef% Registry goto :EndUserPolList
echo %ah%;%el%WebContentEvaluation;DWORD;^0>>"%up%"
echo %ah%;PreventOverride;DWORD;^0>>"%up%"
echo Software\Microsoft\Edge\%ss%%el%d;;DWORD;^0>>"%up%"
echo Software\Microsoft\Edge\%ss%Pua%el%d;;DWORD;^0>>"%up%"
echo %shs%;AppAndBrowser_Edge%ss%Off;DWORD;^1>>"%up%"
echo %shs%;AppAndBrowser_StoreApps%ss%Off;DWORD;^1>>"%up%"
echo %shs%;AppAndBrowser_Pua%ss%Off;DWORD;^1>>"%up%"
%ifNdef% NotDisableSecHealth echo %ntf%;%el%d;DWORD;^0>>"%up%"
:EndUserPolList
endlocal
exit /b 

:MachinePolList
setlocal
%ifdef% ForRestore (
	set NotDisableSecHealth=
	set NotHideSystray=
	set NotDisableWscsvc=
	set DisableCIPolicies=1
	set DisableAppLocker=1
)
echo SOFTWARE\Microsoft\%wd%;DisableAntiSpyware;DWORD;^1>"%mp%"
echo SOFTWARE\Microsoft\%wd%;DisableAntiVirus;DWORD;^1>>"%mp%"
echo SOFTWARE\Microsoft\%wd%\%rtp%;DisableRealtimeMonitoring;DWORD;^1>>"%mp%"
echo SOFTWARE\Microsoft\%wd%\%rtp%;DpaDisabled;DWORD;^1>>"%mp%"
echo SOFTWARE\Microsoft\%wd%\%rtp%;DisableArchiveScanning;DWORD;^1>>"%mp%"
echo SOFTWARE\Policies\Microsoft\%wd%;DisableAntiSpyware;DWORD;^1>>"%mp%"
echo SOFTWARE\Policies\Microsoft\%wd%;DisableAntiVirus;DWORD;^1>>"%mp%"
%ifNdef% ForRestore %ifNdef% Policies goto :EndRealMachinePolList
%ifNdef% NotDisableSecHealth (
	echo %wsc%\Account protection;UILockdown;DWORD;^1>>"%mp%"
	echo %wsc%\Device performance and health;UILockdown;DWORD;^1>>"%mp%"
	echo %wsc%\Family options;UILockdown;DWORD;^1>>"%mp%"
	echo %wsc%\Firewall and network protection;UILockdown;DWORD;^1>>"%mp%"
	echo %wsc%\Notifications;%dl%Notifications;DWORD;^1>>"%mp%"
	echo %spmwd%\UX Configuration;UILockdown;DWORD;^1>>"%mp%"
	echo %spmwd%\UX Configuration;Notification_Suppress;DWORD;^1>>"%mp%"
	echo %spmwd%\UX Configuration;SuppressRebootNotification;DWORD;^1>>"%mp%"
	echo %smps%;%dl%AccountProtectionUI;DWORD;^1>>"%mp%"
	echo %smps%;%dl%AppBrowserUI;DWORD;^1>>"%mp%"
	echo %smps%;%dl%ClearTpmButton;DWORD;^1>>"%mp%"
	echo %smps%;%dl%DeviceSecurityUI;DWORD;^1>>"%mp%"
	echo %smps%;%dl%EnhancedNotifications;DWORD;^1>>"%mp%"
	echo %smps%;%dl%FamilyUI;DWORD;^1>>"%mp%"
	echo %smps%;%dl%HealthUI;DWORD;^1>>"%mp%"
	echo %smps%;%dl%NetworkUI;DWORD;^1>>"%mp%"
	echo %smps%;%dl%Notifications;DWORD;^1>>"%mp%"
	echo %smps%;%dl%TpmFirmwareUpdateWarning;DWORD;^1>>"%mp%"
	echo %smps%;%dl%VirusUI;DWORD;^1>>"%mp%"
	echo %smps%;DisallowExploitProtectionOverride;DWORD;^1>>"%mp%"
	echo %smps%;HideRansomwareDataRecovery;DWORD;^1>>"%mp%"
	echo %smps%;HideSecureBoot;DWORD;^1>>"%mp%"
	echo %smps%;HideTPMTroubleshooting;DWORD;^1>>"%mp%"
	echo %smps%;HideWindowsSecurityNotificationAreaControl;DWORD;^1>>"%mp%"
	echo %wsc%\Device security;%dl%ClearTpmButton;DWORD;^1>>"%mp%"
	echo %wsc%\Device security;%dl%TpmFirmwareUpdateWarning;DWORD;^1>>"%mp%"
	echo %wsc%\Device security;HideSecureBoot;DWORD;^1>>"%mp%"
	echo %wsc%\Device security;HideTPMTroubleshooting;DWORD;^1>>"%mp%"
	echo %wsc%\Virus and threat protection;HideRansomwareRecovery;DWORD;^1>>"%mp%"
)
%ifNdef% NotHideSystray echo %wsc%\Systray;HideSystray;DWORD;^1>>"%mp%"
%ifdef% DisableCIPolicies echo %wsc%\Device security;UILockdown;DWORD;^1>>"%mp%"
echo %wsc%\App and Browser protection;UILockdown;DWORD;^1>>"%mp%"
echo %wsc%\Virus and threat protection;UILockdown;DWORD;^1>>"%mp%"
echo %spm%\MicrosoftEdge\PhishingFilter;%el%dV9;DWORD;^0>>"%mp%"
echo %spm%\MicrosoftEdge\PhishingFilter;PreventOverrideAppRepUnknown;DWORD;^0>>"%mp%"
echo %spm%\MRT;DontOfferThroughWUAU;DWORD;^1>>"%mp%"
echo %spm%\MRT;DontReportInfectionInformation;DWORD;^1>>"%mp%"
echo %spm%\Windows\DeviceGuard;ConfigureSystemGuardLaunch;DWORD;^2>>"%mp%"
echo %spm%\Windows\DeviceGuard;%el%VirtualizationBasedSecurity;DWORD;^0>>"%mp%"
echo %spm%\Windows\DeviceGuard;HVCIMATRequired;DWORD;^0>>"%mp%"
echo %spm%\Windows\DeviceGuard;RequirePlatformSecurityFeatures;DWORD;^0>>"%mp%"
echo %spm%\Windows\System;%el%%ss%;DWORD;^0>>"%mp%"
echo %spm%\Windows\WTDS\Components;NotifyMalicious;DWORD;^0>>"%mp%"
echo %spm%\Windows\WTDS\Components;NotifyPasswordReuse;DWORD;^0>>"%mp%"
echo %spm%\Windows\WTDS\Components;NotifyUnsafeApp;DWORD;^0>>"%mp%"
echo %spm%\Windows\WTDS\Components;Service%el%d;DWORD;^0>>"%mp%"
echo %spm%\Windows\%cv%\Internet Settings\Zones\3;180F;DWORD;^0>>"%mp%"
echo %spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3;180F;DWORD;^0>>"%mp%"
echo %wsc%\App and Browser protection;DisallowExploitProtectionOverride;DWORD;^1>>"%mp%"
echo %spmwd%;%dl%AntiSpyware;DWORD;^1>>"%mp%"
echo %spmwd%;%dl%LocalAdminMerge;DWORD;^1>>"%mp%"
echo %spmwd%;%dl%RoutinelyTakingAction;DWORD;^1>>"%mp%"
echo %spmwd%;AllowFastServiceStartup;DWORD;^0>>"%mp%"
echo %spmwd%;PUAProtection;DWORD;^0>>"%mp%"
echo %spmwd%;RandomizeScheduleTaskTimes;DWORD;^0>>"%mp%"
echo %spmwd%;ServiceKeepAlive;DWORD;^0>>"%mp%"
echo %spmwd%\Exclusions;%dl%AutoExclusions;DWORD;^1>>"%mp%"
echo %spmwd%\Exclusions;HideExclusionsFromLocalAdmins;DWORD;^0>>"%mp%"
echo %spmwd%\Exclusions;HideExclusionsFromLocalUsers;DWORD;^0>>"%mp%"
echo %spmwd%\MpEngine;%el%FileHashComputation;DWORD;^0>>"%mp%"
echo %spmwd%\MpEngine;MpBafsExtendedTimeout;DWORD;^0>>"%mp%"
echo %spmwd%\MpEngine;MpCloudBlockLevel;DWORD;^0>>"%mp%"
echo %spmwd%\MpEngine;Mp%el%Pus;DWORD;^0>>"%mp%"
echo %spmwd%\NIS\Consumers\IPS;%dl%ProtocolRecognition;DWORD;^1>>"%mp%"
echo %spmwd%\NIS\Consumers\IPS;%dl%SignatureRetirement;DWORD;^1>>"%mp%"
echo %spmwd%\NIS\Consumers\IPS;ThrottleDetectionEventsRate;DWORD;^0>>"%mp%"
echo %spmp%;AllowArchiveScanning;DWORD;^0>>"%mp%"
echo %spmp%;AllowBehaviorMonitoring;DWORD;^0>>"%mp%"
echo %spmp%;AllowCloudProtection;DWORD;^0>>"%mp%"
echo %spmp%;AllowDatagramProcessingOnWinServer;DWORD;^0>>"%mp%"
echo %spmp%;AllowEmailScanning;DWORD;^0>>"%mp%"
echo %spmp%;AllowFullScanOnMappedNetworkDrives;DWORD;^0>>"%mp%"
echo %spmp%;AllowFullScanRemovableDriveScanning;DWORD;^0>>"%mp%"
echo %spmp%;AllowIOAVProtection;DWORD;^0>>"%mp%"
echo %spmp%;AllowIntrusionPreventionSystem;DWORD;^0>>"%mp%"
echo %spmp%;AllowNetworkProtectionDownLevel;DWORD;^0>>"%mp%"
echo %spmp%;AllowNetworkProtectionOnWinServer;DWORD;^0>>"%mp%"
echo %spmp%;AllowOnAccessProtection;DWORD;^0>>"%mp%"
echo %spmp%;AllowRealtimeMonitoring;DWORD;^0>>"%mp%"
echo %spmp%;AllowScanningNetworkFiles;DWORD;^0>>"%mp%"
echo %spmp%;AllowScriptScanning;DWORD;^0>>"%mp%"
echo %spmp%;AllowUserUIAccess;DWORD;^1>>"%mp%"
echo %spmp%;ASRRules;SZ;>>"%mp%"
echo %spmp%;AvgCPULoadFactor;DWORD;^5>>"%mp%"
echo %spmp%;CheckForSignaturesBeforeRunningScan;DWORD;^0>>"%mp%"
echo %spmp%;CloudBlockLevel;DWORD;^0>>"%mp%"
echo %spmp%;CloudExtendedTimeout;DWORD;^0>>"%mp%"
echo %spmp%;DaysToRetainCleanedMalware;DWORD;^0>>"%mp%"
echo %spmp%;%dl%CatchupFullScan;DWORD;^1>>"%mp%"
echo %spmp%;%dl%CatchupQuickScan;DWORD;^1>>"%mp%"
echo %spmp%;%dl%LocalAdminMerge;DWORD;^1>>"%mp%"
echo %spmp%;%el%ControlledFolderAccess;DWORD;^0>>"%mp%"
echo %spmp%;%el%LowCPUPriority;DWORD;^1>>"%mp%"
echo %spmp%;%el%NetworkProtection;DWORD;^0>>"%mp%"
echo %spmp%;PUAProtection;DWORD;^0>>"%mp%"
echo %spmp%;RealTimeScanDirection;DWORD;^1>>"%mp%"
echo %spmp%;ScanParameter;DWORD;^1>>"%mp%"
echo %spmp%;ScheduleQuickScanTime;DWORD;^0>>"%mp%"
echo %spmp%;ScheduleScanDay;DWORD;^8>>"%mp%"
echo %spmp%;ScheduleScanTime;DWORD;^0>>"%mp%"
echo %spmp%;SecurityIntelligenceLocation;SZ;>>"%mp%"
echo %spmp%;SignatureUpdateFallbackOrder;SZ;>>"%mp%"
echo %spmp%;SignatureUpdateFileSharesSources;SZ;>>"%mp%"
echo %spmp%;SignatureUpdateInterval;DWORD;^0>>"%mp%"
echo %spmp%;SubmitSamplesConsent;DWORD;^2>>"%mp%"
echo %spmwd%\%rtp%;%dl%BehaviorMonitoring;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%InformationProtectionControl;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%IntrusionPreventionSystem;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%IOAVProtection;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%OnAccessProtection;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%RawWriteNotification;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%RealtimeMonitoring;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%ScanOnRealtime%el%;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;%dl%ScriptScanning;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;LocalSettingOverride%dl%BehaviorMonitoring;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;LocalSettingOverride%dl%IntrusionPreventionSystem;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;LocalSettingOverride%dl%IOAVProtection;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;LocalSettingOverride%dl%OnAccessProtection;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;LocalSettingOverride%dl%RealtimeMonitoring;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;LocalSettingOverrideRealtimeScanDirection;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;RealtimeScanDirection;DWORD;^2>>"%mp%"
echo %spmwd%\Reporting;%dl%EnhancedNotifications;DWORD;^1>>"%mp%"
echo %spmwd%\Reporting;%dl%GenericRePorts;DWORD;^1>>"%mp%"
echo %spmwd%\Reporting;WppTracingComponents;DWORD;^0>>"%mp%"
echo %spmwd%\Reporting;WppTracingLevel;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;%dl%ArchiveScanning;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%CatchupFullScan;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%CatchupQuickScan;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%EmailScanning;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%Heuristics;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%RemovableDriveScanning;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%ReparsePointScanning;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%RestorePoint;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%ScanningMappedNetworkDrivesForFullScan;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;%dl%ScanningNetworkFiles;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;LowCpuPriority;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;ScanOnlyIfIdle;DWORD;^1>>"%mp%"
echo %spmwd%\Signature Updates;%dl%ScanOnUpdate;DWORD;^1>>"%mp%"
echo %spmwd%\Signature Updates;%dl%ScheduledSignatureUpdateOnBattery;DWORD;^1>>"%mp%"
echo %spmwd%\Signature Updates;%dl%UpdateOnStartupWithoutEngine;DWORD;^1>>"%mp%"
echo %spmwd%\Signature Updates;ForceUpdateFromMU;DWORD;^0>>"%mp%"
echo %spmwd%\Signature Updates;RealtimeSignatureDelivery;DWORD;^0>>"%mp%"
echo %spmwd%\Signature Updates;ScheduleTime;DWORD;144^0>>"%mp%"
echo %spmwd%\Signature Updates;Signature%dl%Notification;DWORD;^1>>"%mp%"
echo %spmwd%\Signature Updates;SignatureUpdateCatchupInterval;DWORD;^2>>"%mp%"
echo %spmwd%\Signature Updates;UpdateOnStartUp;DWORD;^0>>"%mp%"
echo %spmwd%\%ss%;ConfigureAppInstallControl;SZ;Anywhere>>"%mp%"
echo %spmwd%\%ss%;ConfigureAppInstallControl%el%d;DWORD;^1>>"%mp%"
echo %spmwd%\Spynet;%dl%BlockAtFirstSeen;DWORD;^1>>"%mp%"
echo %spmwd%\Spynet;LocalSettingOverrideSpynetReporting;DWORD;^0>>"%mp%"
echo %spmwd%\Spynet;SpynetReporting;DWORD;^0>>"%mp%"
echo %spmwd%\Spynet;SubmitSamplesConsent;DWORD;^2>>"%mp%"
echo %spweg%\ASR;ExploitGuard_ASR_Rules;DWORD;^0>>"%mp%"
echo %spweg%\Controlled Folder Access;%el%ControlledFolderAccess;DWORD;^0>>"%mp%"
echo %spweg%\Network Protection;%el%NetworkProtection;DWORD;^0>>"%mp%"
echo %smpd%;AllowArchiveScanning;DWORD;^0>>"%mp%"
echo %smpd%;AllowBehaviorMonitoring;DWORD;^0>>"%mp%"
echo %smpd%;AllowCloudProtection;DWORD;^0>>"%mp%"
echo %smpd%;AllowEmailScanning;DWORD;^0>>"%mp%"
echo %smpd%;AllowFullScanOnMappedNetworkDrives;DWORD;^0>>"%mp%"
echo %smpd%;AllowFullScanRemovableDriveScanning;DWORD;^0>>"%mp%"
echo %smpd%;AllowIntrusionPreventionSystem;DWORD;^0>>"%mp%"
echo %smpd%;AllowIOAVProtection;DWORD;^0>>"%mp%"
echo %smpd%;AllowOnAccessProtection;DWORD;^0>>"%mp%"
echo %smpd%;AllowRealtimeMonitoring;DWORD;^0>>"%mp%"
echo %smpd%;AllowScanningNetworkFiles;DWORD;^0>>"%mp%"
echo %smpd%;AllowScriptScanning;DWORD;^0>>"%mp%"
echo %smpd%;AllowUserUIAccess;DWORD;^1>>"%mp%"
echo %smpd%;AttackSurfaceReductionOnlyExclusions;SZ;>>"%mp%"
echo %smpd%;AttackSurfaceReductionRules;SZ;>>"%mp%"
echo %smpd%;AvgCPULoadFactor;DWORD;^5>>"%mp%"
echo %smpd%;CheckForSignaturesBeforeRunningScan;DWORD;^0>>"%mp%"
echo %smpd%;CloudBlockLevel;DWORD;^0>>"%mp%"
echo %smpd%;CloudExtendedTimeout;DWORD;^0>>"%mp%"
echo %smpd%;DaysToRetainCleanedMalware;DWORD;^0>>"%mp%"
echo %smpd%;%dl%CatchupFullScan;DWORD;^1>>"%mp%"
echo %smpd%;%dl%CatchupQuickScan;DWORD;^1>>"%mp%"
echo %smpd%;%el%ControlledFolderAccess;DWORD;^0>>"%mp%"
echo %smpd%;%el%LowCPUPriority;DWORD;^1>>"%mp%"
echo %smpd%;%el%NetworkProtection;DWORD;^0>>"%mp%"
echo %smpd%;PUAProtection;DWORD;^0>>"%mp%"
echo %smpd%;RealTimeScanDirection;DWORD;^1>>"%mp%"
echo %smpd%;ScanParameter;DWORD;^1>>"%mp%"
echo %smpd%;ScheduleQuickScanTime;DWORD;^0>>"%mp%"
echo %smpd%;ScheduleScanDay;DWORD;^8>>"%mp%"
echo %smpd%;ScheduleScanTime;DWORD;^0>>"%mp%"
echo %smpd%;SignatureUpdateInterval;DWORD;^0>>"%mp%"
echo %smpd%;SubmitSamplesConsent;DWORD;^2>>"%mp%"
echo %smpd%;ThreatSeverityDefaultAction;SZ;>>"%mp%"
echo %smpm%\%ss%;%el%AppInstallControl;DWORD;^0>>"%mp%"
echo %smpm%\%ss%;%el%%ss%InShell;DWORD;^0>>"%mp%"
echo %smpm%\%ss%;PreventOverrideForFilesInShell;DWORD;^0>>"%mp%"
echo %spm%\Edge;%ss%%el%d;DWORD;^0>>"%mp%"
echo %spm%\Edge;%ss%Pua%el%d;DWORD;^0>>"%mp%"
echo %spm%\Edge;PreventOverride;DWORD;^0>>"%mp%"
echo %att%;ScanWithAntiVirus;DWORD;^1>>"%mp%"
echo %spmwd%\Quarantine;PurgeItemsAfterDelay;DWORD;^30>>"%mp%"
echo %spmwd%\Quarantine;LocalSettingOverridePurgeItemsAfterDelay;DWORD;^0>>"%mp%"
echo %spmwd%\Device Control;DefaultEnforcement;DWORD;^1>>"%mp%"
echo %spmwd%\Features;DeviceControl%el%d;DWORD;^0>>"%mp%"
echo %spmwd%\Features;PassiveRemediation;DWORD;^0>>"%mp%"
echo %spmwd%\Features;TDTFeature%el%d;DWORD;^2>>"%mp%"
echo %spmwd%\MpEngine;%dl%GradualRelease;DWORD;^0>>"%mp%"
echo %spmwd%\NIS;%dl%DatagramProcessing;DWORD;^1>>"%mp%"
echo %spmwd%\NIS;%dl%ProtocolRecognition;DWORD;^1>>"%mp%"
echo %spmwd%\NIS;AllowSwitchToAsyncInspection;DWORD;^0>>"%mp%"
echo %spmwd%\NIS;%el%ConvertWarnToBlock;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;%dl%AsyncScanOnOpen;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;IOAVMaxSize;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;Oobe%el%RtpAndSigUpdate;DWORD;^0>>"%mp%"
echo %spmwd%\Remediation\Behavioral Network Blocks\Brute Force Protection;BruteForceProtectionConfiguredState;DWORD;^4>>"%mp%"
echo %spmwd%\Remediation\Behavioral Network Blocks\Remote Encryption Protection;RemoteEncryptionProtectionConfiguredState;DWORD;^4>>"%mp%"
echo %spmwd%\Scan;%dl%PackedExeScanning;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;AllowPause;DWORD;^1>>"%mp%"
echo %spmwd%\Scan;ArchiveMaxDepth;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;ArchiveMaxSize;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;AvgCPULoadFactor;DWORD;^5>>"%mp%"
echo %spmwd%\Scan;CheckForSignaturesBeforeRunningScan;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;LocalSettingOverrideAvgCPULoadFactor;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;LocalSettingOverrideScanParameters;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;LocalSettingOverrideScheduleDay;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;LocalSettingOverrideScheduleQuickScanTime;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;LocalSettingOverrideScheduleTime;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;QuickScanIncludeExclusions;DWORD;^0>>"%mp%"
echo %spmwd%\Scan;ThrottleForScheduledScanOnly;DWORD;^0>>"%mp%"
echo %spmwd%;%dl%SpecialRunningModes;DWORD;^1>>"%mp%"
echo %spmwd%\Features;%dl%CoreService1DSTelemetry;DWORD;^1>>"%mp%"
echo %spmwd%\Features;%dl%CoreServiceECSIntegration;DWORD;^1>>"%mp%"
echo %spmwd%\%rtp%;AiAgentProtection;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;AiAgentNetworkInspection;DWORD;^0>>"%mp%"
echo %spmwd%\%rtp%;%dl%AntiSpywareRealtimeProtection;DWORD;^1>>"%mp%"
echo %spmwd%\Threats;Threats_ThreatSeverityDefaultAction;DWORD;^1>>"%mp%"
echo %spmwd%\Threats\ThreatSeverityDefaultAction;1;SZ;^6>>"%mp%"
echo %spmwd%\Threats\ThreatSeverityDefaultAction;2;SZ;^6>>"%mp%"
echo %spmwd%\Threats\ThreatSeverityDefaultAction;4;SZ;^6>>"%mp%"
echo %spmwd%\Threats\ThreatSeverityDefaultAction;5;SZ;^6>>"%mp%"
echo %spm%\Windows\DeviceGuard;ConfigureKernelShadowStacksLaunch;DWORD;^2>>"%mp%"
echo %spmp%;AiAgentProtection;DWORD;^0>>"%mp%"
echo %spmp%;AiAgentNetworkInspection;DWORD;^0>>"%mp%"
echo %spmp%;%dl%CoreServiceTelemetry;DWORD;^1>>"%mp%"
echo %spmp%;%dl%CoreServiceECSIntegration;DWORD;^1>>"%mp%"
echo %spmp%;%dl%CacheMaintenance;DWORD;^1>>"%mp%"
echo %spmp%;%dl%NetworkFileAccessTimeRestoration;DWORD;^1>>"%mp%"
echo %spmp%;%dl%NetworkProtectionPerfTelemetry;DWORD;^1>>"%mp%"
echo %spmp%;%dl%DatagramProcessing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%DnsParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%DnsOverTcpParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%HttpParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%TlsParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%FtpParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%SmtpParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%SshParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%RdpParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%QuicParsing;DWORD;^1>>"%mp%"
echo %spmp%;%dl%InboundConnectionFiltering;DWORD;^1>>"%mp%"
echo %spmp%;%el%DnsSinkhole;DWORD;^0>>"%mp%"
:EndRealMachinePolList
%ifNdef% ForRestore %ifNdef% Registry goto :EndRegistryMachinePolList
echo %ah%;%el%WebContentEvaluation;DWORD;^0>>"%mp%"
echo %smw%\%cv%\Shell Extensions\Blocked;{09A47860-11B0-4DA5-AFA5-26D86198A780};SZ;>>"%mp%"
echo %scl%\exefile\shell\open;No%ss%;SZ;>>"%mp%"
echo %scl%\exefile\shell\runas;No%ss%;SZ;>>"%mp%"
echo %scl%\exefile\shell\runasuser;No%ss%;SZ;>>"%mp%"
%ifNdef% NotDisableSecHealth (
	echo %smwd% Security Center\Notifications;%dl%EnhancedNotifications;DWORD;^1>>"%mp%"
	echo %smwd% Security Center\Virus and threat protection;FilesBlockedNotification%dl%d;DWORD;^1>>"%mp%"
	echo %smwd% Security Center\Virus and threat protection;NoActionNotification%dl%d;DWORD;^1>>"%mp%"
	echo %smwd% Security Center\Virus and threat protection;SummaryNotification%dl%d;DWORD;^1>>"%mp%"
)
echo %smwd%;%dl%AntiSpyware;DWORD;^1>>"%mp%"
echo %smwd%;%dl%AntiVirus;DWORD;^1>>"%mp%"
echo %smwd%;HybridMode%el%d;DWORD;^0>>"%mp%"
echo %smwd%;PUAProtection;DWORD;^0>>"%mp%"
echo %smwd%;ProductStatus;DWORD;^2>>"%mp%"
echo %smwd%;ProductType;DWORD;^0>>"%mp%"
echo %smwd%\CoreService;%dl%CoreService1DSTelemetry;DWORD;^1>>"%mp%"
echo %smwd%\CoreService;%dl%CoreServiceECSIntegration;DWORD;^1>>"%mp%"
echo %smwd%\CoreService;Md%dl%ResController;DWORD;^1>>"%mp%"
echo %smwd%\CoreService;Md%el%CoreSvcRemediation;DWORD;^0>>"%mp%"
echo %smwd%\Device Control;WddState;DWORD;^0>>"%mp%"
echo %smwd%\Features;%el%CACS;DWORD;^0>>"%mp%"
echo %smwd%\Features;%el%WdAiNiDrv;DWORD;^0>>"%mp%"
echo %smwd%\Features;Protection;DWORD;^0>>"%mp%"
echo %smwd%\Features;TamperProtection;DWORD;^4>>"%mp%"
echo %smwd%\Features;TamperProtectionSource;DWORD;^2>>"%mp%"
echo %ecs%;%el%AdsSymlinkMitigation_MpRamp;DWORD;^0>>"%mp%"
echo %ecs%;%el%BmProcessInfoMetastoreMaintenance_MpRamp;DWORD;^0>>"%mp%"
echo %ecs%;%el%CIWorkaroundOnCFA%el%d_MpRamp;DWORD;^0>>"%mp%"
echo %ecs%;Md%dl%ResController;DWORD;^1>>"%mp%"
echo %ecs%;Mp%dl%PropBagNotification;DWORD;^1>>"%mp%"
echo %ecs%;Mp%dl%ResourceMonitoring;DWORD;^1>>"%mp%"
echo %ecs%;Mp%el%NoMetaStoreProcessInfoContainer;DWORD;^0>>"%mp%"
echo %ecs%;Mp%el%PurgeHipsCache;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_AdvertiseLogonMinutesFeature;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_%el%CommonMetricsEvents;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_%el%ImpersonationOnNetworkResourceScan;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_%el%PersistedScanV2;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_Kernel_%el%FolderGuardOnPostCreate;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_Kernel_SystemIoRequestWorkOnBehalfOf;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_Md%dl%1ds;DWORD;^1>>"%mp%"
echo %ecs%;MpFC_Md%el%CoreService;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_Rtp%el%%df%erConfigMonitoring;DWORD;^0>>"%mp%"
echo %ecs%;MpForceDllHostScanExeOnOpen;DWORD;^0>>"%mp%"
echo %smwd%\%rtp%;%dl%AsyncScanOnOpen;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%RealtimeMonitoring;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;Dpa%dl%d;DWORD;^1>>"%mp%"
echo %smwd%\Scan;AvgCPULoadFactor;DWORD;^5>>"%mp%"
echo %smwd%\Scan;%dl%ArchiveScanning;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%EmailScanning;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%RemovableDriveScanning;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%ScanningMappedNetworkDrivesForFullScan;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%ScanningNetworkFiles;DWORD;^1>>"%mp%"
echo %smwd%\Scan;LowCpuPriority;DWORD;^1>>"%mp%"
echo %smwd%\Signature Updates;%dl%DefaultSigs;DWORD;^1>>"%mp%"
echo %smwd%\Spynet;MAPSconcurrency;DWORD;^0>>"%mp%"
echo %smwd%\Spynet;SpyNetReporting;DWORD;^0>>"%mp%"
echo %smwd%\Spynet;SubmitSamplesConsent;DWORD;^0>>"%mp%"
echo %smwd%\Threats\ThreatSeverityDefaultAction;0;DWORD;^9>>"%mp%"
echo %smwd%\Threats\ThreatSeverityDefaultAction;1;DWORD;^9>>"%mp%"
echo %smwd%\Threats\ThreatSeverityDefaultAction;2;DWORD;^9>>"%mp%"
echo %smwd%\Threats\ThreatSeverityDefaultAction;3;DWORD;^9>>"%mp%"
echo %smwd%\Threats\ThreatSeverityDefaultAction;4;DWORD;^9>>"%mp%"
echo %smwd%\Threats\ThreatSeverityDefaultAction;5;DWORD;^9>>"%mp%"
echo SOFTWARE\Microsoft\RemovalTools\MpGears;HeartbeatTrackingIndex;DWORD;^0>>"%mp%"
echo %wdeg%\ASR;%el%ASRConsumers;DWORD;^0>>"%mp%"
echo %wdeg%\Controlled Folder Access;%el%ControlledFolderAccess;DWORD;^0>>"%mp%"
echo %wdeg%\Network Protection;%el%NetworkProtection;DWORD;^0>>"%mp%"
%ifNdef% NotDisableSecHealth (echo %ntf%;%el%d;DWORD;^0>>"%mp%")
echo %scc%\CI\Policy;VerifiedAndReputablePolicyState;DWORD;^0>>"%mp%"
%ifdef% DisableCIPolicies echo %scc%\CI\Config;VulnerableDriverBlocklist%el%;DWORD;^0>>"%mp%"
echo %smwd%;SmartLockerMode;DWORD;^0>>"%mp%"
echo %smwd%;VerifiedAndReputableTrustMode%el%d;DWORD;^0>>"%mp%"
%ifNdef% NotDisableSecHealth (echo %smwd% Security Center\Device security;UILockdown;DWORD;^1>>"%mp%")
echo %sccd%;%el%VirtualizationBasedSecurity;DWORD;^0>>"%mp%"
echo %sccd%;RequirePlatformSecurityFeatures;DWORD;^0>>"%mp%"
echo %sccd%;RequireMicrosoftSignedBootChain;DWORD;^0>>"%mp%"
echo %sccd%;Locked;DWORD;^0>>"%mp%"
echo %sccd%\Scenarios\CredentialGuard;%el%d;DWORD;^0>>"%mp%"
echo %hvci%;%el%d;DWORD;^0>>"%mp%"
echo %hvci%;HVCIMATRequired;DWORD;^0>>"%mp%"
echo %hvci%;Locked;DWORD;^0>>"%mp%"
echo %sccd%\Scenarios\KernelShadowStacks;%el%d;DWORD;^0>>"%mp%"
echo %sccd%\Scenarios\KernelShadowStacks;AuditMode%el%d;DWORD;^0>>"%mp%"
echo %sccd%\Scenarios\KernelShadowStacks;Was%el%dBy;DWORD;^4>>"%mp%"
echo %sccd%\Scenarios\SystemGuard;%el%d;DWORD;^0>>"%mp%"
echo %scc%\Lsa;LsaCfgFlags;DWORD;^0>>"%mp%"
echo %scc%\Lsa;RunAsPPL;DWORD;^0>>"%mp%"
echo %scc%\Lsa;RunAsPPLBoot;DWORD;^0>>"%mp%"
echo %scc%\WMI\Autologger\%df%erApiLogger;Start;DWORD;^0>>"%mp%"
echo %scc%\WMI\Autologger\%df%erAuditLogger;Start;DWORD;^0>>"%mp%"
echo %smw%\%cv%\Explorer;%ss%%el%d;SZ;Off>>"%mp%"
echo %smw%\%cv%\Explorer;Aic%el%d;SZ;Anywhere>>"%mp%"
echo %wtds%\Components;Service%el%d;DWORD;^0>>"%mp%"
echo %wtds%\Components;NotifyUnsafeApp;DWORD;^0>>"%mp%"
echo %wtds%\Components;NotifyPasswordReuse;DWORD;^0>>"%mp%"
echo %wtds%\Components;NotifyMalicious;DWORD;^0>>"%mp%"
echo %wtds%\Components;CaptureThreatWindow;DWORD;^0>>"%mp%"
echo %wtds%\FeatureFlags;BlockUxDisabled;DWORD;^1>>"%mp%"
echo %wtds%\FeatureFlags;TelemetryCalls%el%d;DWORD;^0>>"%mp%"
echo %smw%\Windows Error Reporting;%dl%d;DWORD;^1>>"%mp%"
%ifdef% DisableAppLocker echo %evc%AppID/Operational;%el%d;DWORD;^0>>"%mp%"
%ifdef% DisableAppLocker echo %evc%AppLocker/EXE and DLL;%el%d;DWORD;^0>>"%mp%"
%ifdef% DisableAppLocker echo %evc%AppLocker/MSI and Script;%el%d;DWORD;^0>>"%mp%"
%ifdef% DisableAppLocker echo %evc%AppLocker/Packaged app-Deployment;%el%d;DWORD;^0>>"%mp%"
%ifdef% DisableAppLocker echo %evc%AppLocker/Packaged app-Execution;%el%d;DWORD;^0>>"%mp%"
echo %evc%CodeIntegrity/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%DeviceGuard/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-Adminless/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-Audit-Configuration-Client/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-EnterpriseData-FileRevocationManager/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-Isolation-BrokeringFileSystem/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-LessPrivilegedAppContainer/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-Mitigations/KernelMode;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-Mitigations/UserMode;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-Netlogon/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-SPP-UX-GenuineCenter-Logging/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-SPP-UX-Notifications/ActionCenter;%el%d;DWORD;^0>>"%mp%"
echo %evc%Security-UserConsentVerifier/Audit;%el%d;DWORD;^0>>"%mp%"
echo %evc%SecurityMitigationsBroker/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%SENSE/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%SenseIR/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%WDAG-PolicyEvaluator-CSP/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%WDAG-PolicyEvaluator-GP/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%%wd%/Operational;%el%d;DWORD;^0>>"%mp%"
echo %evc%%wd%/WHC;%el%d;DWORD;^0>>"%mp%"
echo %evc%Windows Firewall With Advanced Security/ConnectionSecurity;%el%d;DWORD;^0>>"%mp%"
echo %smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic;%el%d;DWORD;^0>>"%mp%"
echo %scc%\WMI\Autologger\SenseAuditLogger;Start;DWORD;^0>>"%mp%"
echo %ecs%;MpFC_%el%AiPlatform;DWORD;^0>>"%mp%"
echo %smwd%\Features;TDTFeature%el%d;DWORD;^2>>"%mp%"
echo %smwd%\%rtp%;AiAgentProtection;DWORD;^0>>"%mp%"
echo %smwd%\%rtp%;AiAgentNetworkInspection;DWORD;^0>>"%mp%"
echo %smwd%\%rtp%;%dl%AntiSpywareRealtimeProtection;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%BehaviorMonitoring;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%IOAVProtection;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%OnAccessProtection;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%ScriptScanning;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%IntrusionPreventionSystem;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%RawWriteNotification;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;%dl%ScanOnRealtime%el%;DWORD;^1>>"%mp%"
echo %smwd%\%rtp%;Oobe%el%RtpAndSigUpdate;DWORD;^0>>"%mp%"
echo %smwd%\MpEngine;MpCloudBlockLevel;DWORD;^0>>"%mp%"
echo %smwd%\MpEngine;MpBafsExtendedTimeout;DWORD;^0>>"%mp%"
echo %smwd%\MpEngine;%el%FileHashComputation;DWORD;^0>>"%mp%"
echo %smwd%\Spynet;%dl%BlockAtFirstSeen;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%CatchupFullScan;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%CatchupQuickScan;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%Heuristics;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%PackedExeScanning;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%ReparsePointScanning;DWORD;^1>>"%mp%"
echo %smwd%\Scan;%dl%RestorePoint;DWORD;^1>>"%mp%"
echo %smwd%\Scan;CheckForSignaturesBeforeRunningScan;DWORD;^0>>"%mp%"
echo %smwd%\Signature Updates;%dl%ScanOnUpdate;DWORD;^1>>"%mp%"
echo %smwd%\Signature Updates;%dl%ScheduledSignatureUpdateOnBattery;DWORD;^1>>"%mp%"
echo %smwd%\Signature Updates;%dl%UpdateOnStartupWithoutEngine;DWORD;^1>>"%mp%"
echo %smwd%\Quarantine;PurgeItemsAfterDelay;DWORD;^30>>"%mp%"
echo %smwd%\Exclusions;%dl%AutoExclusions;DWORD;^1>>"%mp%"
echo %smwd%\UX Configuration;%dl%PrivacyMode;DWORD;^1>>"%mp%"
echo %smwd%\UX Configuration;AllowNonAdminFunctionality;DWORD;^0>>"%mp%"
echo SOFTWARE\WOW6432Node\Microsoft\%wd%;%dl%AntiSpyware;DWORD;^1>>"%mp%"
:EndRegistryMachinePolList
%ifNdef% ForRestore %ifNdef% Services goto :EndServicesMachinePolList
for %%s in (Win%df% MDCoreSvc WdNisSvc Sense webthreatdefsvc webthreatdefusersvc WdNisDrv WdAiNisDrv WdBoot WdDevFlt WdFilter MsSecWfp MsSecFlt MsSecCore wtd wesp wespelam KslD) do (echo %scs%\%%~s;Start;DWORD;^4>>"%mp%")
%ifdef% DisableAppLocker for %%s in (AppID AppIDSvc applockerfltr) do (echo %scs%\%%~s;Start;DWORD;^4>>"%mp%")
%ifNdef% NotDisableSecHealth for %%s in (SecurityHealthService SgrmBroker SgrmAgent) do (echo %scs%\%%~s;Start;DWORD;^4>>"%mp%")
%ifNdef% NotDisableSecHealth (%rq% "HKLM\%scs%\wscsvc">nul 2>&1)&&(%ifNdef% NotDisableWscsvc echo %scs%\wscsvc;Start;DWORD;^4>>"%mp%")
echo %scs%\WdFilter\Instances\WdFilter Instance;Altitude;SZ;^0>>"%mp%"
echo %scs%\Win%df%;Start;DWORD;^4>>"%mp%"
echo %scs%\WdBoot;Start;DWORD;^4>>"%mp%"
echo %scs%\WdFilter;Start;DWORD;^4>>"%mp%"
:EndServicesMachinePolList
%ifNdef% ForRestore %ifNdef% Block goto :EndBlockMachinePolList
echo %smwci%\ConfigSecurityPolicy.exe%pdbg%>>"%mp%"
echo %smwci%\DlpUserAgent.exe%pdbg%>>"%mp%"
echo %smwci%\%df%erbootstrapper.exe%pdbg%>>"%mp%"
echo %smwci%\%df%erAiPlatformHost.exe%pdbg%>>"%mp%"
echo %smwci%\%df%erAgentScan.exe%pdbg%>>"%mp%"
echo %smwci%\%df%erSessionHelper.exe%pdbg%>>"%mp%"
echo %smwci%\MdOdrMcpFilter.exe%pdbg%>>"%mp%"
echo %smwci%\mpam-d.exe%pdbg%>>"%mp%"
echo %smwci%\mpam-fe.exe%pdbg%>>"%mp%"
echo %smwci%\mpam-fe_bd.exe%pdbg%>>"%mp%"
echo %smwci%\mpas-d.exe%pdbg%>>"%mp%"
echo %smwci%\mpas-fe.exe%pdbg%>>"%mp%"
echo %smwci%\mpas-fe_bd.exe%pdbg%>>"%mp%"
echo %smwci%\mpav-d.exe%pdbg%>>"%mp%"
echo %smwci%\mpav-fe.exe%pdbg%>>"%mp%"
echo %smwci%\mpav-fe_bd.exe%pdbg%>>"%mp%"
echo %smwci%\UpdatePlatform.amd64fre.exe%pdbg%>>"%mp%"
echo %smwci%\MpCmdRun.exe%pdbg%>>"%mp%"
echo %smwci%\MpCopyAccelerator.exe%pdbg%>>"%mp%"
echo %smwci%\Mp%df%erCoreService.exe%pdbg%>>"%mp%"
echo %smwci%\MpDlpCmd.exe%pdbg%>>"%mp%"
echo %smwci%\MpDlpService.exe%pdbg%>>"%mp%"
echo %smwci%\mpextms.exe%pdbg%>>"%mp%"
echo %smwci%\MpSigStub.exe%pdbg%>>"%mp%"
echo %smwci%\MsMpEng.exe%pdbg%>>"%mp%"
echo %smwci%\MsMpEngCP.exe%pdbg%>>"%mp%"
echo %smwci%\MsSense.exe%pdbg%>>"%mp%"
echo %smwci%\NisSrv.exe%pdbg%>>"%mp%"
echo %smwci%\OfflineScannerShell.exe%pdbg%>>"%mp%"
echo %smwci%\SecureKernel.exe%pdbg%>>"%mp%"
%ifNdef% NotDisableSecHealth (
	echo %smwci%\SecurityHealthHost.exe%pdbg%>>"%mp%"
	echo %smwci%\SecurityHealthService.exe%pdbg%>>"%mp%"
	echo %smwci%\SecurityHealthSetup.exe%pdbg%>>"%mp%"
	echo %smwci%\SecurityHealthSystray.exe%pdbg%>>"%mp%"
	echo %smwci%\SgrmBroker.exe%pdbg%>>"%mp%"
)
echo %smwci%\SenseAP.exe%pdbg%>>"%mp%"
echo %smwci%\SenseAPToast.exe%pdbg%>>"%mp%"
echo %smwci%\SenseCM.exe%pdbg%>>"%mp%"
echo %smwci%\SenseCncProxy.exe%pdbg%>>"%mp%"
echo %smwci%\SenseGPParser.exe%pdbg%>>"%mp%"
echo %smwci%\SenseIdentity.exe%pdbg%>>"%mp%"
echo %smwci%\SenseImdsCollector.exe%pdbg%>>"%mp%"
echo %smwci%\SenseIR.exe%pdbg%>>"%mp%"
echo %smwci%\SenseNdr.exe%pdbg%>>"%mp%"
echo %smwci%\SenseSampleUploader.exe%pdbg%>>"%mp%"
echo %smwci%\SenseTVM.exe%pdbg%>>"%mp%"
echo %smwci%\SenseCE.exe%pdbg%>>"%mp%"
echo %smwci%\%ss%.exe%pdbg%>>"%mp%"
echo %smwci%\CHXSmartScreen.exe%pdbg%>>"%mp%"
if exist "%sysdir%MRT.exe" echo %smwci%\MRT.exe%pdbg%>>"%mp%"
:EndBlockMachinePolList
endlocal
exit /b

:ApplyPol
set "PolFile=%temp%\%ASN%pol.ps1"
del /f /q "%PolFile%">nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "$null|Out-File -FilePath $env:PolFile -Encoding UTF8">nul 2>&1
chcp 65001 >nul 2>&1
echo $csharpCode=@'>>"%PolFile%"
echo using System;using System.Collections.Generic;using System.IO;using System.Text; public class PolRec{public string Key;public string ValueName;public uint Type;public byte[] Data;} public static class PolHandler{ public static List^<PolRec^> Read(string f){ var l=new List^<PolRec^>(); if(!File.Exists(f)^|^|new FileInfo(f).Length^<8)return l; try{ using(var br=new BinaryReader(File.OpenRead(f),Encoding.Unicode)){ if(br.ReadUInt32()!=0x67655250^|^|br.ReadUInt32()!=1)return l; while(br.BaseStream.Position^<br.BaseStream.Length){ if(br.ReadChar()!='[')continue; var r=new PolRec{Key=RS(br)}; if(br.ReadChar()!=';')break; r.ValueName=RS(br); if(br.ReadChar()!=';')break; r.Type=br.ReadUInt32(); if(br.ReadChar()!=';')break; uint sz=br.ReadUInt32(); if(br.ReadChar()!=';')break; if(br.BaseStream.Position+sz^>br.BaseStream.Length)break; r.Data=br.ReadBytes((int)sz); if(br.ReadChar()!=']')break; l.Add(r); } } }catch{} return l; } public static void Write(string f,ICollection^<PolRec^> d){ Directory.CreateDirectory(Path.GetDirectoryName(f)); using(var bw=new BinaryWriter(File.Open(f,FileMode.Create),Encoding.Unicode)){ bw.Write((uint)0x67655250);bw.Write((uint)1); foreach(var r in d){ bw.Write('[');SS(bw,r.Key);bw.Write(';');SS(bw,r.ValueName);bw.Write(';'); bw.Write(r.Type);bw.Write(';');bw.Write((uint)r.Data.Length);bw.Write(';'); bw.Write(r.Data);bw.Write(']'); } } } private static string RS(BinaryReader br){var sb=new StringBuilder();char c;while((c=br.ReadChar())!=0)sb.Append(c);return sb.ToString();} private static void SS(BinaryWriter bw,string v){bw.Write(v.ToCharArray());bw.Write((char)0);} }>>"%PolFile%"
echo '@>>"%PolFile%"
echo Add-Type -TypeDefinition $csharpCode -Language CSharp>>"%PolFile%"
echo $polFile=$env:PolOut>>"%PolFile%"
echo $policies=[System.Collections.Generic.Dictionary[string,PolRec]]::new([StringComparer]::OrdinalIgnoreCase)>>"%PolFile%"
echo [PolHandler]::Read($polFile)^|%%{$policies["$($_.Key);$($_.ValueName)"]=$_}>>"%PolFile%"
echo if($env:PolWork -eq 'Del'){[System.IO.File]::ReadAllLines($env:PolIn)^|?{-not[string]::IsNullOrWhiteSpace($_)}^|%%{$parts=$_.Split(';');$key="$($parts[0]);$($parts[1])";$policies.Remove($key)}}else{[System.IO.File]::ReadAllLines($env:PolIn)^|?{-not[string]::IsNullOrWhiteSpace($_)}^|%%{$parts=$_.Split(';');$key="$($parts[0]);$($parts[1])";$type=$parts[2];$val=$parts[3];$rec=[PolRec]::new();$rec.Key=$parts[0];$rec.ValueName=$parts[1];if($type.Equals("DWORD",4)){$rec.Type=4;$rec.Data=[BitConverter]::GetBytes([uint32]::Parse($val))}else{$rec.Type=1;$rec.Data=[Text.Encoding]::Unicode.GetBytes($val+[char]0)};$policies[$key]=$rec}}>>"%PolFile%"
echo $finalPolicies=[System.Collections.Generic.List[PolRec]]::new($policies.Values)>>"%PolFile%"
echo [PolHandler]::Write($polFile,$finalPolicies)>>"%PolFile%"
exit /b

:Policies
%msg% "Generation of auxiliary policy lists..." "Генерация вспомогательных списков политик..."
call :ApplyPol
call :UserPolList
call :MachinePolList
%msg% "Processing GroupPolicy\User\Registry.pol..." "Обработка GroupPolicy\User\Registry.pol..."
set PolWork=Add
set "PolIn=%up%"
set "PolOut=%sysdir%GroupPolicy\User\Registry.pol"
chcp 437 >nul 2>&1
%psc% -f "%PolFile%">nul 2>&1
chcp 65001 >nul 2>&1
%msg% "Processing GroupPolicy\Machine\Registry.pol..." "Обработка GroupPolicy\Machine\Registry.pol..."
set "PolIn=%mp%"
set "PolOut=%sysdir%GroupPolicy\Machine\Registry.pol"
chcp 437 >nul 2>&1
%psc% -f "%PolFile%">nul 2>&1
chcp 65001 >nul 2>&1
del /f /q "%PolFile%">nul 2>&1
set "PolFile="
del /f /q "%up%">nul 2>&1
del /f /q "%mp%">nul 2>&1
exit /b

:PoliciesHKU
%ra% "HKU\%~1\%att%" /v "SaveZoneInformation" %d1%>nul 2>&1
%ra% "HKU\%~1\%att%" /v "HideZoneInfoOnProperties" %d1%>nul 2>&1
%ra% "HKU\%~1\%att%" /v "ScanWithAntiVirus" %d1%>nul 2>&1
%ra% "HKU\%~1\%smw%\%cv%\Policies\Associations" /v "DefaultFileTypeRisk" /t %dw% /d 6152 /f>nul 2>&1
%ra% "HKU\%~1\%spm%\Edge" /v "%ss%%el%d" %d0%>nul 2>&1
%ra% "HKU\%~1\%spm%\Edge" /v "%ss%Pua%el%d" %d0%>nul 2>&1
%ra% "HKU\%~1\%spm%\Edge" /v "PreventOverride" %d0%>nul 2>&1
%ra% "HKU\%~1\%spm%\Windows\%cv%\Internet Settings\Zones\3" /v "180F" %d0%>nul 2>&1
%ra% "HKU\%~1\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3" /v "180F" %d0%>nul 2>&1
exit /b

:PoliciesReg
%msg% "Applying group policies in registry..." "Применение групповых политик в реестре..."
%ra% "HKLM\%smwd%\Features" /v "TamperProtection" /t %dw% /d 4 /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "TamperProtectionSource" /t %dw% /d 2 /f>nul 2>&1 
%ra% "HKLM\%hvci%" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%sccd%" /v "%el%VirtualizationBasedSecurity" %d0%>nul 2>&1
%ra% "HKLM\%scc%\CI\Policy" /v "VerifiedAndReputablePolicyState" %d0%>nul 2>&1
%ifdef% DisableCIPolicies %ra% "HKLM\%scc%\CI\Config" /v "VulnerableDriverBlocklist%el%" %d0%>nul 2>&1
call :CheckAV||%ifNdef% SAFEBOOT_OPTION goto :SkipPolReg
%ra% "HKLM\%spmwd%" /v "%dl%AntiSpyware" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "%dl%Antivirus" %d1%>nul 2>&1
:SkipPolReg
%ra% "HKLM\%spmwd%" /v "AllowFastServiceStartup" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "%dl%LocalAdminMerge" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "%dl%RoutinelyTakingAction" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "PUAProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "RandomizeScheduleTaskTimes" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "ServiceKeepAlive" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Device Control" /v "DefaultEnforcement" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Exclusions" /v "%dl%AutoExclusions" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Exclusions" /v "HideExclusionsFromLocalAdmins" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Exclusions" /v "HideExclusionsFromLocalUsers" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Features" /v "DeviceControl%el%d" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Features" /v "PassiveRemediation" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Features" /v "TDTFeature%el%d" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%spmwd%\MpEngine" /v "%dl%GradualRelease" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\MpEngine" /v "%el%FileHashComputation" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\MpEngine" /v "MpBafsExtendedTimeout" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\MpEngine" /v "MpCloudBlockLevel" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\MpEngine" /v "Mp%el%Pus" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS" /v "%dl%DatagramProcessing" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS" /v "%dl%ProtocolRecognition" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS" /v "AllowSwitchToAsyncInspection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS" /v "%el%ConvertWarnToBlock" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS\Consumers\IPS" /v "%dl%ProtocolRecognition" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS\Consumers\IPS" /v "%dl%SignatureRetirement" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\NIS\Consumers\IPS" /v "ThrottleDetectionEventsRate" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowArchiveScanning" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowBehaviorMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowCloudProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowDatagramProcessingOnWinServer" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowEmailScanning" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowFullScanOnMappedNetworkDrives" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowFullScanRemovableDriveScanning" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowIOAVProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowIntrusionPreventionSystem" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowNetworkProtectionDownLevel" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowNetworkProtectionOnWinServer" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowOnAccessProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowRealtimeMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowScanningNetworkFiles" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowScriptScanning" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AllowUserUIAccess" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "ASRRules" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "AvgCPULoadFactor" /t %dw% /d 5 /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "CheckForSignaturesBeforeRunningScan" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "CloudBlockLevel" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "CloudExtendedTimeout" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "DaysToRetainCleanedMalware" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%CatchupFullScan" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%CatchupQuickScan" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%LocalAdminMerge" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%el%ControlledFolderAccess" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%el%LowCPUPriority" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%el%NetworkProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "PUAProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "RealTimeScanDirection" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "ScanParameter" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "ScheduleQuickScanTime" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "ScheduleScanDay" /t %dw% /d 8 /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "ScheduleScanTime" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "SecurityIntelligenceLocation" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "SignatureUpdateFallbackOrder" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "SignatureUpdateFileSharesSources" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "SignatureUpdateInterval" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "SubmitSamplesConsent" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%AsyncScanOnOpen" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%BehaviorMonitoring" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%InformationProtectionControl" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%IntrusionPreventionSystem" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%IOAVProtection" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%OnAccessProtection" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%RawWriteNotification" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%RealtimeMonitoring" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%ScanOnRealtime%el%" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%ScriptScanning" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "IOAVMaxSize" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "LocalSettingOverride%dl%BehaviorMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "LocalSettingOverride%dl%IntrusionPreventionSystem" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "LocalSettingOverride%dl%IOAVProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "LocalSettingOverride%dl%OnAccessProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "LocalSettingOverride%dl%RealtimeMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "LocalSettingOverrideRealtimeScanDirection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "Oobe%el%RtpAndSigUpdate" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "RealtimeScanDirection" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Spynet" /v "%dl%BlockAtFirstSeen" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Spynet" /v "LocalSettingOverrideSpynetReporting" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Spynet" /v "SpynetReporting" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Spynet" /v "SubmitSamplesConsent" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "%dl%ScanOnUpdate" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "%dl%ScheduledSignatureUpdateOnBattery" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "%dl%UpdateOnStartupWithoutEngine" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "ForceUpdateFromMU" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "MeteredConnectionUpdates" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "RealtimeSignatureDelivery" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "ScheduleTime" /t %dw% /d 1440 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "SharedSignatureRootUpdateAtScheduledTimeOnly" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "Signature%dl%Notification" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "SignatureUpdateCatchupInterval" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Signature Updates" /v "UpdateOnStartUp" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Remediation\Behavioral Network Blocks\Brute Force Protection" /v "BruteForceProtectionConfiguredState" /t %dw% /d 4 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Remediation\Behavioral Network Blocks\Remote Encryption Protection" /v "RemoteEncryptionProtectionConfiguredState" /t %dw% /d 4 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Reporting" /v "%dl%EnhancedNotifications" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Reporting" /v "%dl%GenericRePorts" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Reporting" /v "%el%DynamicSignatureDroppedEventReporting" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Reporting" /v "WppTracingComponents" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Reporting" /v "WppTracingLevel" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%ArchiveScanning" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%CatchupFullScan" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%CatchupQuickScan" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%EmailScanning" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%Heuristics" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%PackedExeScanning" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%RemovableDriveScanning" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%ReparsePointScanning" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%RestorePoint" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%ScanningMappedNetworkDrivesForFullScan" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "%dl%ScanningNetworkFiles" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "AllowPause" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "ArchiveMaxDepth" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "ArchiveMaxSize" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "AvgCPULoadFactor" /t %dw% /d 5 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "CheckForSignaturesBeforeRunningScan" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "LocalSettingOverrideAvgCPULoadFactor" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "LocalSettingOverrideScanParameters" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "LocalSettingOverrideScheduleDay" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "LocalSettingOverrideScheduleQuickScanTime" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "LocalSettingOverrideScheduleTime" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "LowCpuPriority" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "QuickScanIncludeExclusions" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "ScanOnlyIfIdle" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Scan" /v "ThrottleForScheduledScanOnly" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\Quarantine" /v "PurgeItemsAfterDelay" /t %dw% /d 30 /f>nul 2>&1
%ra% "HKLM\%spmwd%\Quarantine" /v "LocalSettingOverridePurgeItemsAfterDelay" %d0%>nul 2>&1
%ra% "HKLM\%spweg%\ASR" /v "ExploitGuard_ASR_Rules" %d0%>nul 2>&1
%rd% "HKLM\%spweg%\ASR" /v "ExploitGuard_ASR_ASROnlyPerRuleExclusions" /f>nul 2>&1
%ra% "HKLM\%spweg%\Controlled Folder Access" /v "%el%ControlledFolderAccess" %d0%>nul 2>&1
%ra% "HKLM\%spweg%\Network Protection" /v "%el%NetworkProtection" %d0%>nul 2>&1
%ra% "HKLM\%wsc%\App and Browser protection" /v "DisallowExploitProtectionOverride" %d1%>nul 2>&1
%ra% "HKLM\%spm%\Edge" /v "%ss%%el%d" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Edge" /v "%ss%Pua%el%d" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Edge" /v "PreventOverride" %d0%>nul 2>&1
%ra% "HKLM\%spm%\MicrosoftEdge\PhishingFilter" /v "%el%dV9" %d0%>nul 2>&1
%ra% "HKLM\%spm%\MicrosoftEdge\PhishingFilter" /v "PreventOverride" %d0%>nul 2>&1
%ra% "HKLM\%spm%\MicrosoftEdge\PhishingFilter" /v "PreventOverrideAppRepUnknown" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\System" /v "%el%%ss%" %d0%>nul 2>&1
%rd% "HKLM\%spm%\Windows\System" /v "Shell%ss%Level" /f>nul 2>&1
%ra% "HKLM\%spmwd%\%ss%" /v "ConfigureAppInstallControl%el%d" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%ss%" /v "ConfigureAppInstallControl" /t %sz% /d "Anywhere" /f>nul 2>&1
%ra% "HKLM\%spm%\Windows\WTDS\Components" /v "Service%el%d" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\WTDS\Components" /v "NotifyUnsafeApp" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\WTDS\Components" /v "NotifyMalicious" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\WTDS\Components" /v "NotifyPasswordReuse" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\WTDS\Components" /v "CaptureThreatWindow" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "DeployConfigCIPolicy" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "RequirePlatformSecurityFeatures" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "%el%VirtualizationBasedSecurity" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "HVCIMATRequired" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "HypervisorEnforcedCodeIntegrity" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "LsaCfgFlags" %d0%>nul 2>&1
%rd% "HKLM\%spm%\Windows\DeviceGuard" /v "ConfigCIPolicyFilePath" /f>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "ConfigureKernelShadowStacksLaunch" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%spm%\Windows\DeviceGuard" /v "ConfigureSystemGuardLaunch" /t %dw% /d 2 /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\DeviceGuard" /v "MachineIdentityIsolation" /f>nul 2>&1
%ra% "HKLM\%spm%\Windows\System" /v "RunAsPPL" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\%cv%\Internet Settings\Zones\3" /v "180F" %d0%>nul 2>&1
%ra% "HKLM\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3" /v "180F" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowArchiveScanning" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowBehaviorMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowCloudProtection" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowEmailScanning" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowFullScanOnMappedNetworkDrives" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowFullScanRemovableDriveScanning" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowIntrusionPreventionSystem" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowIOAVProtection" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowOnAccessProtection" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowRealtimeMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowScanningNetworkFiles" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowScriptScanning" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AllowUserUIAccess" %d1%>nul 2>&1
%ra% "HKLM\%smpd%" /v "AttackSurfaceReductionOnlyExclusions" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%smpd%" /v "AttackSurfaceReductionRules" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%smpd%" /v "AvgCPULoadFactor" /t %dw% /d 5 /f>nul 2>&1
%ra% "HKLM\%smpd%" /v "CheckForSignaturesBeforeRunningScan" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "CloudBlockLevel" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "CloudExtendedTimeout" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "DaysToRetainCleanedMalware" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "%dl%CatchupFullScan" %d1%>nul 2>&1
%ra% "HKLM\%smpd%" /v "%dl%CatchupQuickScan" %d1%>nul 2>&1
%ra% "HKLM\%smpd%" /v "%el%ControlledFolderAccess" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "%el%LowCPUPriority" %d1%>nul 2>&1
%ra% "HKLM\%smpd%" /v "%el%NetworkProtection" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "PUAProtection" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "RealTimeScanDirection" %d1%>nul 2>&1
%ra% "HKLM\%smpd%" /v "ScanParameter" %d1%>nul 2>&1
%ra% "HKLM\%smpd%" /v "ScheduleQuickScanTime" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "ScheduleScanDay" /t %dw% /d "8" /f>nul 2>&1
%ra% "HKLM\%smpd%" /v "ScheduleScanTime" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "SignatureUpdateInterval" %d0%>nul 2>&1
%ra% "HKLM\%smpd%" /v "SubmitSamplesConsent" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%smpd%" /v "ThreatSeverityDefaultAction" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%smpm%\%ss%" /v "%el%AppInstallControl" %d0%>nul 2>&1
%ra% "HKLM\%smpm%\%ss%" /v "%el%%ss%InShell" %d0%>nul 2>&1
%ra% "HKLM\%smpm%\%ss%" /v "PreventOverrideForFilesInShell" %d0%>nul 2>&1
%ra% "HKLM\%att%" /v "ScanWithAntiVirus" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%" /v "%dl%SpecialRunningModes" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Features" /v "%dl%CoreService1DSTelemetry" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Features" /v "%dl%CoreServiceECSIntegration" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "AiAgentProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "AiAgentNetworkInspection" %d0%>nul 2>&1
%ra% "HKLM\%spmwd%\%rtp%" /v "%dl%AntiSpywareRealtimeProtection" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Threats" /v "Threats_ThreatSeverityDefaultAction" %d1%>nul 2>&1
%ra% "HKLM\%spmwd%\Threats\ThreatSeverityDefaultAction" /v "1" /t %sz% /d "6" /f>nul 2>&1
%ra% "HKLM\%spmwd%\Threats\ThreatSeverityDefaultAction" /v "2" /t %sz% /d "6" /f>nul 2>&1
%ra% "HKLM\%spmwd%\Threats\ThreatSeverityDefaultAction" /v "4" /t %sz% /d "6" /f>nul 2>&1
%ra% "HKLM\%spmwd%\Threats\ThreatSeverityDefaultAction" /v "5" /t %sz% /d "6" /f>nul 2>&1
%ra% "HKLM\%spmp%" /v "AiAgentProtection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "AiAgentNetworkInspection" %d0%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%CoreServiceTelemetry" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%CoreServiceECSIntegration" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%CacheMaintenance" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%NetworkFileAccessTimeRestoration" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%NetworkProtectionPerfTelemetry" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%DatagramProcessing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%DnsParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%DnsOverTcpParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%HttpParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%TlsParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%FtpParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%SmtpParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%SshParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%RdpParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%QuicParsing" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%dl%InboundConnectionFiltering" %d1%>nul 2>&1
%ra% "HKLM\%spmp%" /v "%el%DnsSinkhole" %d0%>nul 2>&1
%ifNdef% NotDisableSecHealth (
	%msg% "Hide some security pages..." "Скрытие некоторых страниц безопасности..."
	%ra% "HKLM\%wsc%\Account protection" /v "UILockdown" %d1%>nul 2>&1	
	%ra% "HKLM\%wsc%\Device performance and health" /v "UILockdown" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Family options" /v "UILockdown" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Firewall and network protection" /v "UILockdown" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Notifications" /v "%dl%Notifications" %d1%>nul 2>&1
	%ra% "HKLM\%spmwd%\UX Configuration" /v "UILockdown" %d1%>nul 2>&1
	%ra% "HKLM\%spmwd%\UX Configuration" /v "Notification_Suppress" %d1%>nul 2>&1
	%ra% "HKLM\%spmwd%\UX Configuration" /v "SuppressRebootNotification" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%AccountProtectionUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%AppBrowserUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%ClearTpmButton" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%DeviceSecurityUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%EnhancedNotifications" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%FamilyUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%HealthUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%NetworkUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%Notifications" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%TpmFirmwareUpdateWarning" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "%dl%VirusUI" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "DisallowExploitProtectionOverride" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "HideRansomwareDataRecovery" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "HideSecureBoot" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "HideTPMTroubleshooting" %d1%>nul 2>&1
	%ra% "HKLM\%smps%" /v "HideWindowsSecurityNotificationAreaControl" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Device security" /v "%dl%ClearTpmButton" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Device security" /v "%dl%TpmFirmwareUpdateWarning" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Device security" /v "HideSecureBoot" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Device security" /v "HideTPMTroubleshooting" %d1%>nul 2>&1
	%ra% "HKLM\%wsc%\Virus and threat protection" /v "HideRansomwareRecovery" %d1%>nul 2>&1
)
%ifNdef% NotHideSystray %ra% "HKLM\%wsc%\Systray" /v "HideSystray" %d1%>nul 2>&1
%ifdef% DisableCIPolicies %ra% "HKLM\%wsc%\Device security" /v "UILockdown" %d1%>nul 2>&1
%ra% "HKLM\%wsc%\App and Browser protection" /v "UILockdown" %d1%>nul 2>&1
%ra% "HKLM\%wsc%\Virus and threat protection" /v "UILockdown" %d1%>nul 2>&1
%ra% "HKLM\%spm%\MRT" /v "DontOfferThroughWUAU" %d1%>nul 2>&1
%ra% "HKLM\%spm%\MRT" /v "DontReportInfectionInformation" %d1%>nul 2>&1
%ra% "HKLM\%smw%\%cv%\Policies\System\Audit" /v "ProcessCreationIncludeCmdLine_%el%d" %d0%>nul 2>&1
%ra% "HKLM\System\CurrentControlSet\Policies\EarlyLaunch" /v "DriverLoadPolicy" /t %dw% /d 7 /f>nul 2>&1
%ifdef% NotDisableSecHealth goto :EndHideSetting
%msg% "Hide some settings..." "Скрытие некоторых настроек..."
set "HidePath=HKLM\%smw%\%cv%\Policies\Explorer"
%rq% "%HidePath%" /v "SettingsPageVisibility">nul 2>&1||(%ra% "%HidePath%" /v "SettingsPageVisibility" /t %sz% /d "hide:windows%df%er" /f>nul 2>&1&goto :EndHideSetting)
set "SettingsPageVisibility="
for /f "tokens=2*" %%a in ('%rq% "%HidePath%" /v "SettingsPageVisibility" 2^>nul') do set "SettingsPageVisibility=%%b"
if "%SettingsPageVisibility%"==";" set SettingsPageVisibility=
if "%SettingsPageVisibility%"=="hide:" set SettingsPageVisibility=
%ifNdef% SettingsPageVisibility (%ra% "%HidePath%" /v "SettingsPageVisibility" /t %sz% /d "hide:windows%df%er" /f>nul 2>&1&goto :EndHideSetting)
echo "%SettingsPageVisibility%"|%find% /i "windows%df%er">nul 2>&1&&goto :EndHideSetting
echo "%SettingsPageVisibility%"|%find% /i "showonly:">nul 2>&1&&goto :EndHideSetting
%ra% "%HidePath%" /v "SettingsPageVisibility" /t %sz% /d "%SettingsPageVisibility%;windows%df%er" /f>nul 2>&1
:EndHideSetting
exit /b

:TasksDisable
%msg% "Disabling tasks in the scheduler..." "Отключение заданий в планировщике..."
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Cache Maintenance" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Cleanup" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Scheduled Scan" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Verification" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Update" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\AppID\%ss%Specific" /%dl%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Change /TN "Microsoft\Windows\AppID\PolicyConverter" /%dl%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Change /TN "Microsoft\Windows\AppID\VerifiedPublisherCertStoreCheck" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh" /%dl%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\Windows Error Reporting\QueueReporting" /%dl%>nul 2>&1
exit /b

:TasksForReDisabling
%msg% "Adding tasks to the scheduler for re-disabling after updates..." "Добавление заданий в планировщик для пере-отключения после обновлений..."
%schtasks% /Query 2>nul | %findstr% /C:"ReDisabling %df%er">nul 2>&1&&(chcp 437 >nul 2>&1&%psc% -c "Get-ScheduledTask -TaskPath \"\ReDisabling %df%er\*\" | Unregister-ScheduledTask -Confirm:$false">nul 2>&1&chcp 65001 >nul 2>&1)
%schtasks% /Delete /tn "ReDisabling %df%er\Events" /f>nul 2>&1
%schtasks% /Delete /tn "ReDisabling %df%er\Tasks" /f>nul 2>&1
%schtasks% /Delete /tn "ReDisabling %df%er" /f>nul 2>&1                
%schtasks% /Create /tn "ReDisabling %df%er\Group Policies Update"                                             /tr "powershell.exe -NoP -Wi H -C gpupdate /force" /sc onlogon /ru "NT SERVICE\TrustedInstaller" /rl HIGHEST /f>nul 2>&1
%ifNdef% Registry goto :SkipReDisablingRegTasks
%schtasks% /Create /tn "ReDisabling %df%er\Smartscreen ReDisable"                                             /tr "cmd.exe /c reg.exe delete \"HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\" /f & reg.exe delete \"HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\" /f" %tiT%>nul 2>&1 
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\%wd% Cache Maintenance"                                      /tr "schtasks /change /tn \"Microsoft\Windows\%wd%\%wd% Cache Maintenance\" /disable" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\%wd% Cleanup"                                                /tr "schtasks /change /tn \"Microsoft\Windows\%wd%\%wd% Cleanup\" /disable"           %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\%wd% Scheduled Scan"                                         /tr "schtasks /change /tn \"Microsoft\Windows\%wd%\%wd% Scheduled Scan\" /disable"    %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\%wd% Verification"                                           /tr "schtasks /change /tn \"Microsoft\Windows\%wd%\%wd% Verification\" /disable"      %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\%wd% Update"                                                 /tr "schtasks /change /tn \"Microsoft\Windows\%wd%\%wd% Update\" /disable"            %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\AppID %ss%Specific"                                   /tr "schtasks /change /tn \"Microsoft\Windows\AppID\%ss%Specific\" /disable"                           %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Tasks\AppID PolicyConverter"                                       /tr "schtasks /change /tn \"Microsoft\Windows\AppID\PolicyConverter\" /disable"                               %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Tasks\AppID VerifiedPublisherCertStoreCheck"                       /tr "schtasks /change /tn \"Microsoft\Windows\AppID\VerifiedPublisherCertStoreCheck\" /disable"               %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\ExploitGuard MDM policy Refresh OFF"                         /tr "schtasks /change /tn \"Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh\" /disable"        %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Tasks\Windows Error Reporting QueueReporting"                      /tr "schtasks /change /tn \"Microsoft\Windows\Windows Error Reporting\QueueReporting\" /disable"              %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Events\AppID Operational"                                          /tr "reg.exe add \"HKLM\%evc%AppID/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Events\AppLocker EXE and DLL"                                      /tr "reg.exe add \"HKLM\%evc%AppLocker/EXE and DLL\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Events\AppLocker MSI and Script"                                   /tr "reg.exe add \"HKLM\%evc%AppLocker/MSI and Script\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Events\AppLocker Packaged app-Deployment"                          /tr "reg.exe add \"HKLM\%evc%AppLocker/Packaged app-Deployment\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%ifdef% DisableAppLocker %schtasks% /Create /tn "ReDisabling %df%er\Events\AppLocker Packaged app-Execution"                           /tr "reg.exe add \"HKLM\%evc%AppLocker/Packaged app-Execution\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\CodeIntegrity Operational"                                  /tr "reg.exe add \"HKLM\%evc%CodeIntegrity/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\DeviceGuard Operational"                                    /tr "reg.exe add \"HKLM\%evc%DeviceGuard/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-Adminless Operational"                             /tr "reg.exe add \"HKLM\%evc%Security-Adminless/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-Audit-Configuration-Client Operational"            /tr "reg.exe add \"HKLM\%evc%Security-Audit-Configuration-Client/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-EnterpriseData-FileRevocationManager Operational"  /tr "reg.exe add \"HKLM\%evc%Security-EnterpriseData-FileRevocationManager/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-Isolation-BrokeringFileSystem Operational"         /tr "reg.exe add \"HKLM\%evc%Security-Isolation-BrokeringFileSystem/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-LessPrivilegedAppContainer Operational"            /tr "reg.exe add \"HKLM\%evc%Security-LessPrivilegedAppContainer/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-Mitigations KernelMode"                            /tr "reg.exe add \"HKLM\%evc%Security-Mitigations/KernelMode\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-Mitigations UserMode"                              /tr "reg.exe add \"HKLM\%evc%Security-Mitigations/UserMode\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-Netlogon Operational"                              /tr "reg.exe add \"HKLM\%evc%Security-Netlogon/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-SPP-UX-GenuineCenter-Logging Operational"          /tr "reg.exe add \"HKLM\%evc%Security-SPP-UX-GenuineCenter-Logging/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-SPP-UX-Notifications ActionCenter"                 /tr "reg.exe add \"HKLM\%evc%Security-SPP-UX-Notifications/ActionCenter\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Security-UserConsentVerifier Audit"                         /tr "reg.exe add \"HKLM\%evc%Security-UserConsentVerifier/Audit\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\SecurityMitigationsBroker Operational"                      /tr "reg.exe add \"HKLM\%evc%SecurityMitigationsBroker/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\SENSE Operational"                                          /tr "reg.exe add \"HKLM\%evc%SENSE/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\SenseIR Operational"                                        /tr "reg.exe add \"HKLM\%evc%SenseIR/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\WDAG-PolicyEvaluator-CSP Operational"                       /tr "reg.exe add \"HKLM\%evc%WDAG-PolicyEvaluator-CSP/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\WDAG-PolicyEvaluator-GP Operational"                        /tr "reg.exe add \"HKLM\%evc%WDAG-PolicyEvaluator-GP/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\%wd% Operational"                                           /tr "reg.exe add \"HKLM\%evc%%wd%/Operational\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\%wd% WHC"                                                   /tr "reg.exe add \"HKLM\%evc%%wd%/WHC\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\Windows Firewall With Advanced Security ConnectionSecurity" /tr "reg.exe add \"HKLM\%evc%Windows Firewall With Advanced Security/ConnectionSecurity\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
%schtasks% /Create /tn "ReDisabling %df%er\Events\NIS-Driver-WFP Diagnostic"                                  /tr "reg.exe add \"HKLM\%smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic\" /v \"%el%d\" %d0%" %tiT%>nul 2>&1
:SkipReDisablingRegTasks
echo @echo off >"%sysdir%Re%dl%%df%er.cmd"
echo chcp 65001 >>"%sysdir%Re%dl%%df%er.cmd"
echo set df=Defend>>"%sysdir%Re%dl%%df%er.cmd"
echo set dl=Disable>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% NotDisableSecHealth  echo set "procs='MsMpEng.exe','MsMpEngCP.exe','NisSrv.exe','smartscreen.exe','CHXSmartScreen.exe','MsSense.exe','SenseCncProxy.exe','MpCmdRun.exe','Mp%%df%%erCoreService.exe','%%df%%erAiPlatformHost.exe','%%df%%erAgentScan.exe','%%df%%erSessionHelper.exe','MdOdrMcpFilter.exe'">>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth echo set "procs='SecurityHealthService.exe','SecurityHealthHost.exe','SecHealthUI.exe','SecurityHealthSystray.exe','SecurityHealthSetup.exe','MsMpEng.exe','MsMpEngCP.exe','NisSrv.exe','smartscreen.exe','CHXSmartScreen.exe','MsSense.exe','SenseCncProxy.exe','MpCmdRun.exe','Mp%%df%%erCoreService.exe','%%df%%erAiPlatformHost.exe','%%df%%erAgentScan.exe','%%df%%erSessionHelper.exe','MdOdrMcpFilter.exe'">>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% NotDisableSecHealth  echo set "servs='Win%%df%%','MDCoreSvc','MsSecCore','WdNisSvc','Sense','webthreatdefsvc','webthreatdefusersvc','WdNisDrv','WdAiNisDrv','WdDevFlt','WdFilter','WdBoot','MsSecWfp','MsSecFlt','wtd','wesp','wespelam','KslD','MpKslDrv'">>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth %ifNdef% NotDisableWscsvc echo set "servs='SecurityHealthService','Win%%df%%','MDCoreSvc','MsSecCore','WdNisSvc','Sense','SgrmBroker','webthreatdefsvc','webthreatdefusersvc','WdNisDrv','WdAiNisDrv','WdDevFlt','WdFilter','WdBoot','SgrmAgent','MsSecWfp','MsSecFlt','wtd','wesp','wespelam','KslD','MpKslDrv','wscsvc'">>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth %ifdef%  NotDisableWscsvc echo set "servs='SecurityHealthService','Win%%df%%','MDCoreSvc','MsSecCore','WdNisSvc','Sense','SgrmBroker','webthreatdefsvc','webthreatdefusersvc','WdNisDrv','WdAiNisDrv','WdDevFlt','WdFilter','WdBoot','SgrmAgent','MsSecWfp','MsSecFlt','wtd','wesp','wespelam','KslD','MpKslDrv'">>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisableAppLocker echo set "servs=%%servs%%,'AppID','AppIDSvc','applockerfltr'">>"%sysdir%Re%dl%%df%er.cmd"
echo powershell -MTA -NoP -NoL -NonI -EP Bypass -c "$procs = %%procs%%; $servs = %%servs%%; for ($i=0; $i -lt 2; $i++) { foreach ($p in $procs) { Get-CimInstance Win32_Process -Filter \"Name='$p'\" -EA 0 | Invoke-CimMethod -MethodName Terminate -EA 0 | Out-Null }; foreach ($s in $servs) { $fl = if($s -eq 'webthreatdefusersvc'){\"Name LIKE 'webthreatdefusersvc\"+[char]37+\"'\"}elseif($s -eq 'MpKslDrv'){\"Name LIKE 'MpKsl\"+[char]37+\"'\"}else{\"Name='$s'\"}; Get-CimInstance Win32_Service -Filter $fl -EA 0 | Invoke-CimMethod -MethodName StopService -EA 0 | Out-Null } }">>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth echo for %%%%s in (SecurityHealthService.exe SecurityHealthHost.exe SecurityHealthSystray.exe SecHealthUI.exe SecurityHealthSetup.exe MsMpEng.exe MsMpEngCP.exe NisSrv.exe smartscreen.exe CHXSmartScreen.exe MsSense.exe SenseCncProxy.exe MpCmdRun.exe Mp%%df%%erCoreService.exe %%df%%erAiPlatformHost.exe %%df%%erAgentScan.exe %%df%%erSessionHelper.exe MdOdrMcpFilter.exe) do taskkill /im %%%%~s /t /f>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% NotDisableSecHealth  echo for %%%%s in (MsMpEng.exe MsMpEngCP.exe NisSrv.exe smartscreen.exe CHXSmartScreen.exe MsSense.exe SenseCncProxy.exe MpCmdRun.exe Mp%%df%%erCoreService.exe %%df%%erAiPlatformHost.exe %%df%%erAgentScan.exe %%df%%erSessionHelper.exe MdOdrMcpFilter.exe) do taskkill /im %%%%~s /t /f>>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth %ifNdef% NotDisableWscsvc echo for %%%%s in (SecurityHealthService webthreatdefsvc webthreatdefusersvc wtd wscsvc) do sc stop %%%%~s>>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth %ifdef%  NotDisableWscsvc echo for %%%%s in (SecurityHealthService webthreatdefsvc webthreatdefusersvc wtd) do sc stop %%%%~s>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% NotDisableSecHealth  echo for %%%%s in (webthreatdefsvc webthreatdefusersvc wtd) do sc stop %%%%~s>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisableAppLocker echo for %%%%s in (AppID AppIDSvc applockerfltr) do sc stop %%%%~s>>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% Registry goto :SkipRedisableRegKeys
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "%%dl%%AntiSpyware" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "%%dl%%AntiVirus" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "HybridMode%el%d" /t REG_DWORD /d 0 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg delete "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "IsServiceRunning" /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "PUAProtection" /t REG_DWORD /d 0 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "ProductStatus" /t REG_DWORD /d 2 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er" /v "ProductType" /t REG_DWORD /d 0 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er\Features" /v "Protection" /t REG_DWORD /d 0 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er\Features" /v "TamperProtection" /t REG_DWORD /d 4 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er\Features" /v "TamperProtectionSource" /t REG_DWORD /d 2 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg query "HKLM\SOFTWARE\Microsoft\Windows %%df%%er\Features\EcsConfigs"^>nul 2^>^&^1^&^&reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er\Features\EcsConfigs" /v "MpFC_%el%AiPlatform" /t REG_DWORD /d 0 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%RealtimeMonitoring" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
call :CheckAV||goto :SkipRedisableRegPol
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er" /v "%%dl%%AntiSpyware" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er" /v "%%dl%%Antivirus" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er" /v "PUAProtection" /t REG_DWORD /d 0 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%AsyncScanOnOpen" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%BehaviorMonitoring" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%InformationProtectionControl" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%IntrusionPreventionSystem" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%IOAVProtection" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%OnAccessProtection" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%RawWriteNotification" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%RealtimeMonitoring" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%ScanOnRealtime%el%" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "%%dl%%ScriptScanning" /t REG_DWORD /d 1 /f>>"%sysdir%Re%dl%%df%er.cmd"
echo reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows %%df%%er\%rtp%" /v "RealtimeScanDirection" /t REG_DWORD /d 2 /f>>"%sysdir%Re%dl%%df%er.cmd"
:SkipRedisableRegPol
:SkipRedisableRegKeys
%ifdef% Services echo for %%%%s in (Win%%df%% MDCoreSvc MsSecCore WdNisSvc Sense webthreatdefsvc webthreatdefusersvc WdNisDrv WdAiNisDrv WdBoot WdDevFlt WdFilter MsSecWfp MsSecFlt wtd wesp wespelam KslD) do reg query "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s"^&^&reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s" /v "Start" /t REG_DWORD /d 4 /f>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% Services %ifdef% DisableAppLocker echo for %%%%s in (AppID AppIDSvc applockerfltr) do reg query "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s"^&^&reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s" /v "Start" /t REG_DWORD /d 4 /f>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% Services %ifNdef% NotDisableSecHealth %ifNdef% NotDisableWscsvc echo for %%%%s in (SecurityHealthService SgrmBroker SgrmAgent wscsvc) do reg query "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s"^&^&reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s" /v "Start" /t REG_DWORD /d 4 /f>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% Services %ifNdef% NotDisableSecHealth %ifdef% NotDisableWscsvc echo for %%%%s in (SecurityHealthService SgrmBroker SgrmAgent) do reg query "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s"^&^&reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%%%~s" /v "Start" /t REG_DWORD /d 4 /f>>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% Registry goto :SkipReDisableUWP
%ifNdef% DisableCIPolicies goto :SkipReDisableCI
echo set "efi=">>"%sysdir%Re%dl%%df%er.cmd"
echo for %%%%a in (Z Y X W V U T S R Q P O N M L K J I H G F E D) do (mountvol %%%%a: /L ^>nul 2^>^&1 ^|^| if not exist %%%%a:\nul (set "efi=%%%%a:"^&goto :FoundFreeDiskCI))>>"%sysdir%Re%dl%%df%er.cmd"
echo :FoundFreeDiskCI>>"%sysdir%Re%dl%%df%er.cmd"
echo if defined efi (>>"%sysdir%Re%dl%%df%er.cmd"
echo	mountvol %%efi%% /s >>"%sysdir%Re%dl%%df%er.cmd"
echo	md "%%efi%%\EFI\Microsoft\Boot\CIPolicies\%%dl%%d">>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisablePkcsPolicies echo	move /y "%%efi%%\EFI\Microsoft\Boot\*.p7b" "%%efi%%\EFI\Microsoft\Boot\CIPolicies\%%dl%%d\">>"%sysdir%Re%dl%%df%er.cmd"
echo	move /y "%%efi%%\EFI\Microsoft\Boot\CIPolicies\Active\*.cip" "%%efi%%\EFI\Microsoft\Boot\CIPolicies\%%dl%%d\">>"%sysdir%Re%dl%%df%er.cmd"
echo	mountvol %%efi%% /d >>"%sysdir%Re%dl%%df%er.cmd"
echo ) >>"%sysdir%Re%dl%%df%er.cmd"
echo md "%sysdir%CodeIntegrity\CIPolicies\%%dl%%d">>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisablePkcsPolicies echo move /y "%sysdir%CodeIntegrity\*.p7b" "%sysdir%CodeIntegrity\CIPolicies\%%dl%%d\" >>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisablePkcsPolicies echo set "hyperv=">>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisablePkcsPolicies echo bcdedit /enum {current} ^| findstr /i /r /c:"hypervisorlaunchtype  *Auto" /c:"hypervisorlaunchtype  *On" ^>nul 2^>^&1 ^&^& set hyperv^=1>>"%sysdir%Re%dl%%df%er.cmd"
%ifdef% DisablePkcsPolicies echo if defined hyperv move /y "%sysdir%CodeIntegrity\CIPolicies\%%dl%%d\VbsSiPolicy.p7b" "%sysdir%CodeIntegrity\" >>"%sysdir%Re%dl%%df%er.cmd"
echo move /y "%sysdir%CodeIntegrity\CIPolicies\Active\*.cip" "%sysdir%CodeIntegrity\CIPolicies\%%dl%%d\">>"%sysdir%Re%dl%%df%er.cmd"
echo move /y "%sysdir%CodeIntegrity\CIPolicies\%%dl%%d\{60FD87F8-4593-44A0-91B0-2E0DA022F248}.cip" "%sysdir%CodeIntegrity\CIPolicies\Active\">>"%sysdir%Re%dl%%df%er.cmd"
echo move /y "%sysdir%CodeIntegrity\CIPolicies\%%dl%%d\{0283AC0F-FFF1-49AE-ADA1-8A933130CAD6}.cip" "%sysdir%CodeIntegrity\CIPolicies\Active\">>"%sysdir%Re%dl%%df%er.cmd"
:SkipReDisableCI
echo call :BlockUWP chxapp>>"%sysdir%Re%dl%%df%er.cmd"
%ifNdef% NotDisableSecHealth echo call :BlockUWP sechealth>>"%sysdir%Re%dl%%df%er.cmd"
echo exit /b>>"%sysdir%Re%dl%%df%er.cmd"
echo :BlockUWP>>"%sysdir%Re%dl%%df%er.cmd"
echo for /f "tokens=*" %%%%a in ('reg query "%uwpsearch%" /f "*%%~1*" /k 2^^^>nul ^^^| findstr /b /i "HKEY_"') do (>>"%sysdir%Re%dl%%df%er.cmd"
echo 	reg add "HKLM\%appx%\Deprovisioned\%%%%~nxa" /f>>"%sysdir%Re%dl%%df%er.cmd"
echo 	reg add "HKLM\%appx%\EndOfLife\S-1-5-18\%%%%~nxa" /f>>"%sysdir%Re%dl%%df%er.cmd"
echo 	for /f "tokens=*" %%%%b in ('reg query "HKLM\%appx%" ^^^| findstr /R /C:"S-1-5-21-" /C:"S-1-12-1-"') do (>>"%sysdir%Re%dl%%df%er.cmd"
echo 		reg add "HKLM\%appx%\EndOfLife\%%%%~nxb\%%%%~nxa" /f>>"%sysdir%Re%dl%%df%er.cmd"
echo 		reg add "HKLM\%appx%\Deleted\EndOfLife\%%%%~nxb\%%%%~nxa" /f>>"%sysdir%Re%dl%%df%er.cmd"
echo 	) >>"%sysdir%Re%dl%%df%er.cmd"
echo ) >>"%sysdir%Re%dl%%df%er.cmd"
echo exit /b>>"%sysdir%Re%dl%%df%er.cmd"
:SkipReDisableUWP
%schtasks% /Create /tn "ReDisabling %df%er\Re%dl%%df%erCmd" /tr "cmd.exe /c \"%sysdir%Re%dl%%df%er.cmd\"" %tiT% >nul 2>&1
exit /b

:RegistryHKU
%ra% "HKU\%~1\%ah%" /v "%el%WebContentEvaluation" %d0%>nul 2>&1
%ra% "HKU\%~1\%ah%" /v "PreventOverride" %d0%>nul 2>&1
%ra% "HKU\%~1\Software\Microsoft\Edge\%ss%%el%d" /ve /t %dw%  /d 0 /f>nul 2>&1
%ra% "HKU\%~1\Software\Microsoft\Edge\%ss%Pua%el%d" /ve /t %dw%  /d 0 /f>nul 2>&1
%ra% "HKU\%~1\%shs%" /v "AppAndBrowser_Edge%ss%Off" %d1%>nul 2>&1
%ra% "HKU\%~1\%shs%" /v "AppAndBrowser_StoreApps%ss%Off" %d1%>nul 2>&1
%ra% "HKU\%~1\%shs%" /v "AppAndBrowser_Pua%ss%Off" %d1%>nul 2>&1
%ifNdef% NotDisableSecHealth %ra% "HKU\%~1\%ntf%" /v "%el%d" %d0%>nul 2>&1
exit /b

:ASRdel
set "ASRs="
set "ASRd="
set /a ASRn=0
for /f "tokens=1" %%i in ('%rq% "HKLM\%wdeg%\ASR\Rules" 2^>nul ^| %findstr% /B /C:"    "') do call :addrule "%%i"
if %ASRn% gtr 0 %msg% "Disabling attack surface reduction rules ASR..." "Отключение правил сокращения направлений атак ASR..."
chcp 437 >nul 2>&1
if %ASRn% gtr 0 %psc% -c "%sp% -AttackSurfaceReductionRules_Ids %ASRs% -AttackSurfaceReductionRules_Actions %ASRd%">nul 2>&1
chcp 65001 >nul 2>&1
exit /b

:addrule
%rd% "HKLM\%wdeg%\ASR\Rules" /v "%~1" /f>nul 2>&1
%ifdef% ASRs (set "ASRs=%ASRs%,%~1"&set "ASRd=%ASRd%,Disabled"&set /a ASRn+=1)
%ifNdef% ASRs (set "ASRs=%~1"&set "ASRd=Disabled"&set /a ASRn=1)
exit /b

:UnregDll
%msg% "Unregistering security libraries..." "Отмена регистрации библиотек безопасности..."
start "" %regsvr32% /u "%pfwd%\shellext.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\AMMonitoringProvider.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\%df%erCSP.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\MpOAV.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\MpProvider.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\MpUxAgent.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\MsMpCom.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd%\ProtectionManagement.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd% Advanced Threat Protection\Classification\cmicarabicwordbreaker.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd% Advanced Threat Protection\Classification\korwbrkr.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd% Advanced Threat Protection\Classification\mce.dll" /s>nul 2>&1
start "" %regsvr32% /u "%pfwd% Advanced Threat Protection\Classification\upe.dll" /s>nul 2>&1
start "" %regsvr32% /u "%sysdir%%ss%ps.dll" /s>nul 2>&1
start "" %regsvr32% /u "%sysdir%ieapfltr.dll" /s>nul 2>&1
start "" %regsvr32% /u "%sysdir%ThreatResponseEngine.dll" /s>nul 2>&1
start "" %regsvr32% /u "%sysdir%webthreatdefsvc.dll" /s>nul 2>&1
if exist "%pdwd%" for /d %%D in ("%pdwd%\*") do (
	start "" %regsvr32% /u "%%D\shellext.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\AMMonitoringProvider.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\%df%erCSP.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\MpOAV.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\MpProvider.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\MpUxAgent.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\MsMpCom.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\ProtectionManagement.dll" /s>nul 2>&1
)
if exist "%ProgramData%\Microsoft\%wd% Advanced Threat Protection\Platform" for /d %%D in ("%ProgramData%\Microsoft\%wd% Advanced Threat Protection\Platform\*") do (
	start "" %regsvr32% /u "%%D\cmicarabicwordbreaker.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\korwbrkr.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\mce.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%%D\upe.dll" /s>nul 2>&1
)
%ifdef% NotDisableSecHealth goto :SkipHealthDll
start "" %regsvr32% /u "%sysdir%SecurityHealthAgent.dll" /s>nul 2>&1
start "" %regsvr32% /u "%sysdir%SecurityHealthProxyStub.dll" /s>nul 2>&1
if exist "%sysdir%SecurityHealth" for /d %%D in ("%sysdir%SecurityHealth\*") do (
  start "" %regsvr32% /u "%%D\SecurityHealthAgent.dll" /s>nul 2>&1
  start "" %regsvr32% /u "%%D\SecurityHealthProxyStub.dll" /s>nul 2>&1
  start "" %regsvr32% /u "%%D\SecurityHealthSSO.dll" /s>nul 2>&1
)
%ifNdef% NotDisableWscsvc (
	start "" %regsvr32% /u "%sysdir%SecurityCenterBrokerPS.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%sysdir%wscapi.dll" /s>nul 2>&1
	start "" %regsvr32% /u "%sysdir%wscisvif.dll" /s>nul 2>&1
)
:SkipHealthDll
if exist %regsvr% (
	start "" %regsvr% /u "%syswow%\%ss%ps.dll" /s>nul 2>&1
	start "" %regsvr% /u "%syswow%\ieapfltr.dll" /s>nul 2>&1
	%ifNdef% NotDisableSecHealth %ifNdef% NotDisableWscsvc start "" %regsvr% /u "%syswow%\SecurityCenterBrokerPS.dll" /s>nul 2>&1
	start "" %regsvr% /u "%sys%:\Program Files (x86)\%wd%\MpOAV.dll" /s>nul 2>&1
	start "" %regsvr% /u "%sys%:\Program Files (x86)\%wd%\shellext.dll" /s>nul 2>&1
	if exist "%pdwd%" for /d %%D in ("%pdwd%\*") do (
		start "" %regsvr% /u "%%D\x86\MpOAV.dll" /s>nul 2>&1
		start "" %regsvr% /u "%%D\x86\shellext.dll" /s>nul 2>&1
	)
)
exit /b

:Registry
%msg% "Applying registry settings..." "Применение настроек реестра..."
%ra% "HKLM\%ah%" /v "%el%WebContentEvaluation" %d0%>nul 2>&1

%rd% "HKLM\%smw%\%cv%\Shell Extensions\Approved" /v "{09A47860-11B0-4DA5-AFA5-26D86198A780}" /f>nul 2>&1
%ra% "HKLM\%smw%\%cv%\Shell Extensions\Blocked" /v "{09A47860-11B0-4DA5-AFA5-26D86198A780}" /t %sz% /d "" /f>nul 2>&1
%rq% "HKLM\%scl%\*\shell\Windows%df%er">nul 2>&1&&%rd% "HKLM\%scl%\*\shell\Windows%df%er" /f>nul 2>&1
%rq% "HKLM\%scl%\Folder\shell\Windows%df%er">nul 2>&1&&%rd% "HKLM\%scl%\Folder\shell\Windows%df%er" /f>nul 2>&1
%rq% "HKLM\%scl%\Directory\shell\Windows%df%er">nul 2>&1&&%rd% "HKLM\%scl%\Directory\shell\Windows%df%er" /f>nul 2>&1

%ra% "HKLM\%scl%\exefile\shell\open" /v "No%ss%" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%scl%\exefile\shell\runas" /v "No%ss%" /t %sz% /d "" /f>nul 2>&1
%ra% "HKLM\%scl%\exefile\shell\runasuser" /v "No%ss%" /t %sz% /d "" /f>nul 2>&1

%ifNdef% NotDisableSecHealth (
	%ra% "HKLM\%smwd% Security Center\Notifications" /v "%dl%EnhancedNotifications" %d1%>nul 2>&1
	%ra% "HKLM\%smwd% Security Center\Virus and threat protection" /v "FilesBlockedNotification%dl%d" %d1%>nul 2>&1
	%ra% "HKLM\%smwd% Security Center\Virus and threat protection" /v "NoActionNotification%dl%d" %d1%>nul 2>&1
	%ra% "HKLM\%smwd% Security Center\Virus and threat protection" /v "SummaryNotification%dl%d" %d1%>nul 2>&1
)
call :CheckAV||%ifNdef% SAFEBOOT_OPTION goto :SkipRegAV
%ra% "HKLM\%smwd%" /v "%dl%AntiSpyware" %d1%>nul 2>&1
%ra% "HKLM\%smwd%" /v "%dl%AntiVirus" %d1%>nul 2>&1
:SkipRegAV
%ra% "HKLM\%smwd%" /v "HybridMode%el%d" %d0%>nul 2>&1
%rd% "HKLM\%smwd%" /v "IsServiceRunning" /f>nul 2>&1
%ra% "HKLM\%smwd%" /v "PUAProtection" %d0%>nul 2>&1
%ra% "HKLM\%smwd%" /v "ProductStatus" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%smwd%" /v "ProductType" %d0%>nul 2>&1
%rq% "HKLM\%smwd%\CoreService">nul 2>&1||goto :SkipCoreService
%ra% "HKLM\%smwd%\CoreService" /v "%dl%CoreService1DSTelemetry" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\CoreService" /v "%dl%CoreServiceECSIntegration" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\CoreService" /v "Md%dl%ResController" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\CoreService" /v "Md%el%CoreSvcRemediation" %d0%>nul 2>&1
:SkipCoreService
%rq% "HKLM\%smwd%\Device Control">nul 2>&1&&%ra% "HKLM\%smwd%\Device Control" /v "WddState" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "%el%CACS" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "%el%WdAiNiDrv" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "Protection" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "TamperProtection" /t %dw% /d 4 /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "TamperProtectionSource" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%scs%\Win%df%" /v "TamperProtection" /t %dw% /d 4 /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "MpPlatformKillbitsFromEngine" /t REG_BINARY /d "0000000000000000" /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "MpCapability" /t REG_BINARY /d "0000000000000000" /f>nul 2>&1
%rq% "HKLM\%ecs%">nul 2>&1||goto :SkipEcsConfigs
%ra% "HKLM\%ecs%" /v "%el%AdsSymlinkMitigation_MpRamp" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "%el%BmProcessInfoMetastoreMaintenance_MpRamp" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "%el%CIWorkaroundOnCFA%el%d_MpRamp" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Md%dl%ResController" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%dl%PropBagNotification" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%dl%ResourceMonitoring" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%el%NoMetaStoreProcessInfoContainer" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%el%PurgeHipsCache" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_AdvertiseLogonMinutesFeature" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_%el%CommonMetricsEvents" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_%el%ImpersonationOnNetworkResourceScan" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_%el%PersistedScanV2" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Kernel_%el%FolderGuardOnPostCreate" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Kernel_SystemIoRequestWorkOnBehalfOf" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Md%dl%1ds" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Md%el%CoreService" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Rtp%el%%df%erConfigMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpForceDllHostScanExeOnOpen" %d0%>nul 2>&1
:SkipEcsConfigs
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%AsyncScanOnOpen" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%RealtimeMonitoring" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "Dpa%dl%d" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "AvgCPULoadFactor" /t %dw% /d 5 /f>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%ArchiveScanning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%EmailScanning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%RemovableDriveScanning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%ScanningMappedNetworkDrivesForFullScan" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%ScanningNetworkFiles" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "LowCpuPriority" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Signature Updates" /v "%dl%DefaultSigs" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "MAPSconcurrency" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "SpyNetReporting" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "SpyNetReportingLocation" /t %sz% /d "https://0.0.0.0" /f>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "SubmitSamplesConsent" %d0%>nul 2>&1
%rd% "HKLM\%smwd%\Threats\ThreatIDDefaultAction" /f>nul 2>&1
%ra% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /v "0" /t %dw% /d 9 /f>nul 2>&1
%ra% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /v "1" /t %dw% /d 9 /f>nul 2>&1
%ra% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /v "2" /t %dw% /d 9 /f>nul 2>&1
%ra% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /v "3" /t %dw% /d 9 /f>nul 2>&1
%ra% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /v "4" /t %dw% /d 9 /f>nul 2>&1
%ra% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /v "5" /t %dw% /d 9 /f>nul 2>&1
%rd% "HKLM\%smwd%\Threats\ThreatTypeDefaultAction" /f>nul 2>&1
%ra% "HKLM\SOFTWARE\Microsoft\RemovalTools\MpGears" /v "HeartbeatTrackingIndex" %d0%>nul 2>&1
%ra% "HKLM\%wdeg%\ASR" /v "%el%ASRConsumers" %d0%>nul 2>&1
%rd% "HKLM\%wdeg%\ASR\Rules" /f>nul 2>&1
%ra% "HKLM\%wdeg%\Controlled Folder Access" /v "%el%ControlledFolderAccess" %d0%>nul 2>&1
%ra% "HKLM\%wdeg%\Network Protection" /v "%el%NetworkProtection" %d0%>nul 2>&1

%ifNdef% NotDisableSecHealth (%rq% "HKLM\%smw%\%cv%\Run" /v "SecurityHealth">nul 2>&1)&&(
	%rd% "HKLM\%smw%\%cv%\Run" /v "SecurityHealth" /f>nul 2>&1
	%ra% "HKLM\%smw%\%cv%\Run\Autoruns%dl%d" /v "SecurityHealth" /t REG_EXPAND_SZ /d "%%windir%%\system32\SecurityHealthSystray.exe" /f>nul 2>&1
	%ra% "HKLM\%smw%\%cv%\Explorer\StartupApproved\Run" /v "SecurityHealth" /t REG_BINARY /d "FFFFFFFFFFFFFFFFFFFFFFFF" /f>nul 2>&1
)

%ifNdef% NotDisableSecHealth (%ra% "HKLM\%ntf%" /v "%el%d" %d0%>nul 2>&1)

%ra% "HKLM\%scc%\CI\Policy" /v "VerifiedAndReputablePolicyState" %d0%>nul 2>&1
%ifdef% DisableCIPolicies %ra% "HKLM\%scc%\CI\Config" /v "VulnerableDriverBlocklist%el%" %d0%>nul 2>&1
%rd% "HKLM\%scc%\CI\State" /f>nul 2>&1
%ra% "HKLM\%smwd%" /v "SmartLockerMode" %d0%>nul 2>&1
%ra% "HKLM\%smwd%" /v "VerifiedAndReputableTrustMode%el%d" %d0%>nul 2>&1

%ifNdef% NotDisableSecHealth (%ra% "HKLM\%smwd% Security Center\Device security" /v "UILockdown" %d1%>nul 2>&1)
%rd% "HKLM\%hvci%" /v "Was%el%dBy" /f>nul 2>&1
%rd% "HKLM\%hvci%" /v "Was%el%dBySysprep" /f>nul 2>&1
%ra% "HKLM\%sccd%" /v "%el%VirtualizationBasedSecurity" %d0%>nul 2>&1
%ra% "HKLM\%sccd%" /v "RequirePlatformSecurityFeatures" %d0%>nul 2>&1
%ra% "HKLM\%sccd%" /v "RequireMicrosoftSignedBootChain" %d0%>nul 2>&1
%ra% "HKLM\%sccd%" /v "Locked" %d0%>nul 2>&1
%rd% "HKLM\%sccd%\Capabilities" /f>nul 2>&1
%ra% "HKLM\%sccd%\Scenarios\CredentialGuard" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%hvci%" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%hvci%" /v "HVCIMATRequired" %d0%>nul 2>&1
%ra% "HKLM\%hvci%" /v "Locked" %d0%>nul 2>&1
%ra% "HKLM\%sccd%\Scenarios\KernelShadowStacks" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%sccd%\Scenarios\KernelShadowStacks" /v "AuditMode%el%d" %d0%>nul 2>&1
%ra% "HKLM\%sccd%\Scenarios\KernelShadowStacks" /v "Was%el%dBy" /t %dw% /d 4 /f>nul 2>&1
%ra% "HKLM\%sccd%\Scenarios\SystemGuard" /v "%el%d" %d0%>nul 2>&1
%rd% "HKLM\%sccd%\Scenarios\HypervisorEnforcedPagingTranslation" /f>nul 2>&1

%ra% "HKLM\%scc%\Lsa" /v "LsaCfgFlags" %d0%>nul 2>&1
%ra% "HKLM\%scc%\Lsa" /v "RunAsPPL" %d0%>nul 2>&1
%ra% "HKLM\%scc%\Lsa" /v "RunAsPPLBoot" %d0%>nul 2>&1
%rd% "HKLM\%smwci%\LSASS.exe" /v "AuditLevel" /f>nul 2>&1

%ra% "HKLM\%evc%%wd%/Operational" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%evc%%wd%/WHC" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%scc%\WMI\Autologger\%df%erApiLogger" /v "Start" %d0%>nul 2>&1
%ra% "HKLM\%scc%\WMI\Autologger\%df%erAuditLogger" /v "Start" %d0%>nul 2>&1

%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Allow_In" /f>nul 2>&1
%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Allow_Out" /f>nul 2>&1
%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Block_In" /f>nul 2>&1
%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Block_Out" /f>nul 2>&1
%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "Windows%df%er-1" /f>nul 2>&1
%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "Windows%df%er-2" /f>nul 2>&1
%rd% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "Windows%df%er-3" /f>nul 2>&1

%rd% "HKLM\%scc%\Ubpm" /v "CriticalMaintenance_%df%erCleanup" /f>nul 2>&1
%rd% "HKLM\%scc%\Ubpm" /v "CriticalMaintenance_%df%erVerification" /f>nul 2>&1

%tk% /im %ss%.exe /t /f>nul 2>&1
%rd% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /f>nul 2>&1
%rd% "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /f>nul 2>&1

%ra% "HKLM\%smw%\%cv%\Explorer" /v "%ss%%el%d" /t %sz% /d "Off" /f>nul 2>&1
%ra% "HKLM\%smw%\%cv%\Explorer" /v "Aic%el%d" /t %sz% /d "Anywhere" /f>nul 2>&1

%ra% "HKLM\%wtds%\Components" /v "Service%el%d" %d0%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "NotifyUnsafeApp" %d0%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "NotifyPasswordReuse" %d0%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "NotifyMalicious" %d0%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "CaptureThreatWindow" %d0%>nul 2>&1
%ra% "HKLM\%wtds%\FeatureFlags" /v "BlockUxDisabled" %d1%>nul 2>&1
%ra% "HKLM\%wtds%\FeatureFlags" /v "TelemetryCalls%el%d" %d0%>nul 2>&1

%ra% "HKLM\%smw%Mitigation" /v "UserPreference" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%scc%\Session Manager\kernel" /v "MitigationAuditOptions" /t REG_BINARY /d "000000000000202200000000000000200000000000000000" /f>nul 2>&1
%ra% "HKLM\%scc%\Session Manager\kernel" /v "MitigationOptions" /t REG_BINARY /d "002222202220222220000000002000200000000000000000" /f>nul 2>&1
%ra% "HKLM\%scc%\Session Manager\kernel" /v "KernelSEHOP%el%d" %d0%>nul 2>&1
%ra% "HKLM\%scc%\Session Manager\kernel" /v "%dl%ExceptionChainValidation" %d1%>nul 2>&1
%ra% "HKLM\%scc%\SCMConfig" /v "%el%SvchostMitigationPolicy" /t REG_BINARY /d "0000000000000000" /f>nul 2>&1

%ra% "HKLM\%smw%\Windows Error Reporting" /v "%dl%d" %d1%>nul 2>&1

%ra% "HKLM\%scs%\ConDrv" /v Start %d1%>nul 2>&1

%rd% "HKLM\SOFTWARE\Microsoft\AMSI\Providers\{2781761E-28E0-4109-99FE-B9D127C57AFE}" /f>nul 2>&1
%rd% "HKLM\SOFTWARE\Microsoft\AMSI\Providers2\{2781761E-28E0-4109-99FE-B9D127C57AFE}" /f>nul 2>&1
%rd% "HKLM\SOFTWARE\Microsoft\AMSI\UacProviders\{2781761E-28E2-4109-99FE-B9D127C57AFE}" /f>nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "foreach($p in @('%scl%\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}\InprocServer32','SOFTWARE\WOW6432Node\Classes\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}\InprocServer32')){$k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($p,$true);if($k){$v=$k.GetValue('',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames);if($v){$t=$k.GetValueKind('');$k.SetValue('DisabledPath',$v,$t);$k.DeleteValue('',$false)};$k.Close()}}">nul 2>&1
chcp 65001 >nul 2>&1

%ra% "HKLM\%scc%\WMI\Autologger\SenseAuditLogger" /v "Start" %d0%>nul 2>&1
%rq% "HKLM\%ecs%">nul 2>&1&&%ra% "HKLM\%ecs%" /v "MpFC_%el%AiPlatform" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "TDTFeature%el%d" /t %dw% /d 2 /f>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "AiAgentProtection" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "AiAgentNetworkInspection" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%AntiSpywareRealtimeProtection" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%BehaviorMonitoring" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%IOAVProtection" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%OnAccessProtection" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%ScriptScanning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%IntrusionPreventionSystem" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%RawWriteNotification" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%ScanOnRealtime%el%" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "Oobe%el%RtpAndSigUpdate" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\MpEngine" /v "MpCloudBlockLevel" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\MpEngine" /v "MpBafsExtendedTimeout" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\MpEngine" /v "%el%FileHashComputation" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "%dl%BlockAtFirstSeen" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%CatchupFullScan" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%CatchupQuickScan" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%Heuristics" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%PackedExeScanning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%ReparsePointScanning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "%dl%RestorePoint" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Scan" /v "CheckForSignaturesBeforeRunningScan" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Signature Updates" /v "%dl%ScanOnUpdate" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Signature Updates" /v "%dl%ScheduledSignatureUpdateOnBattery" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Signature Updates" /v "%dl%UpdateOnStartupWithoutEngine" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Quarantine" /v "PurgeItemsAfterDelay" /t %dw% /d 30 /f>nul 2>&1
%ra% "HKLM\%smwd%\Exclusions" /v "%dl%AutoExclusions" %d1%>nul 2>&1
%rd% "HKLM\%wdeg%\Controlled Folder Access\ProtectedFolders" /f>nul 2>&1
%rd% "HKLM\%wdeg%\Controlled Folder Access\AllowedApplications" /f>nul 2>&1
%ra% "HKLM\%smwd%\UX Configuration" /v "%dl%PrivacyMode" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\UX Configuration" /v "AllowNonAdminFunctionality" %d0%>nul 2>&1
%ra% "HKLM\SOFTWARE\WOW6432Node\Microsoft\%wd%" /v "%dl%AntiSpyware" %d1%>nul 2>&1
%ifdef% DisableAdminProtection %ra% "HKLM\%smw%\%cv%\Policies\System" /v "TypeOfAdminApprovalMode" %d1%>nul 2>&1
%bcdedit% /deletevalue {current} vsmlaunchtype>nul 2>&1
%rq% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%">nul 2>&1 && (
	for /f "tokens=2 delims={}" %%a in ('%rq% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /ve 2^>nul ^| %find% "{"') do %ra% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /v "DisabledCLSID" /t %sz% /d "{%%a}" /f>nul 2>&1
	%rd% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /ve /f>nul 2>&1
	%ra% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /v "Autorun" %d0%>nul 2>&1
)

call :EventsWork 0
call :CleanCaches

%msg% "Disabling UWP apps..." "Отключение UWP приложений..."
%ifNdef% NotDisableSecHealth call :BlockUWP sechealth
call :BlockUWP chxapp
exit /b

:EventsWork
if "%~1"=="0" %msg% "Disabling security event logs..." "Отключение журналов событий безопасности..."
if "%~1"=="1" %msg% "Enabling security event logs..." "Включение журналов событий безопасности..."
set "aplEvt=%DisableAppLocker%"
if "%~1"=="1" set "aplEvt=1"
%ifdef% aplEvt %rq% "HKLM\%evc%AppID/Operational">nul 2>&1&&%ra% "HKLM\%evc%AppID/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%ifdef% aplEvt %rq% "HKLM\%evc%AppLocker/EXE and DLL">nul 2>&1&&%ra% "HKLM\%evc%AppLocker/EXE and DLL" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%ifdef% aplEvt %rq% "HKLM\%evc%AppLocker/MSI and Script">nul 2>&1&&%ra% "HKLM\%evc%AppLocker/MSI and Script" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%ifdef% aplEvt %rq% "HKLM\%evc%AppLocker/Packaged app-Deployment">nul 2>&1&&%ra% "HKLM\%evc%AppLocker/Packaged app-Deployment" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%ifdef% aplEvt %rq% "HKLM\%evc%AppLocker/Packaged app-Execution">nul 2>&1&&%ra% "HKLM\%evc%AppLocker/Packaged app-Execution" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
set "aplEvt="
%rq% "HKLM\%evc%CodeIntegrity/Operational">nul 2>&1&&%ra% "HKLM\%evc%CodeIntegrity/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%DeviceGuard/Operational">nul 2>&1&&%ra% "HKLM\%evc%DeviceGuard/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-Adminless/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-Adminless/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-Audit-Configuration-Client/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-Audit-Configuration-Client/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-EnterpriseData-FileRevocationManager/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-EnterpriseData-FileRevocationManager/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-Isolation-BrokeringFileSystem/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-Isolation-BrokeringFileSystem/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-LessPrivilegedAppContainer/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-LessPrivilegedAppContainer/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-Mitigations/KernelMode">nul 2>&1&&%ra% "HKLM\%evc%Security-Mitigations/KernelMode" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-Mitigations/UserMode">nul 2>&1&&%ra% "HKLM\%evc%Security-Mitigations/UserMode" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-Netlogon/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-Netlogon/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-SPP-UX-GenuineCenter-Logging/Operational">nul 2>&1&&%ra% "HKLM\%evc%Security-SPP-UX-GenuineCenter-Logging/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-SPP-UX-Notifications/ActionCenter">nul 2>&1&&%ra% "HKLM\%evc%Security-SPP-UX-Notifications/ActionCenter" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Security-UserConsentVerifier/Audit">nul 2>&1&&%ra% "HKLM\%evc%Security-UserConsentVerifier/Audit" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%SecurityMitigationsBroker/Operational">nul 2>&1&&%ra% "HKLM\%evc%SecurityMitigationsBroker/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%SENSE/Operational">nul 2>&1&&%ra% "HKLM\%evc%SENSE/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%SenseIR/Operational">nul 2>&1&&%ra% "HKLM\%evc%SenseIR/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%WDAG-PolicyEvaluator-CSP/Operational">nul 2>&1&&%ra% "HKLM\%evc%WDAG-PolicyEvaluator-CSP/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%WDAG-PolicyEvaluator-GP/Operational">nul 2>&1&&%ra% "HKLM\%evc%WDAG-PolicyEvaluator-GP/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%%wd%/Operational">nul 2>&1&&%ra% "HKLM\%evc%%wd%/Operational" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%%wd%/WHC">nul 2>&1&&%ra% "HKLM\%evc%%wd%/WHC" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%evc%Windows Firewall With Advanced Security/ConnectionSecurity">nul 2>&1&&%ra% "HKLM\%evc%Windows Firewall With Advanced Security/ConnectionSecurity" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
%rq% "HKLM\%smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic">nul 2>&1&&%ra% "HKLM\%smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic" /v "%el%d" /t %dw% /d %~1 /f>nul 2>&1
exit /b

:EventsCount
set /a eventscount=0
set /a eventenabled=0
%ifdef% DisableAppLocker %rq% "HKLM\%evc%AppID/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%AppID/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%ifdef% DisableAppLocker %rq% "HKLM\%evc%AppLocker/EXE and DLL" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%AppLocker/EXE and DLL" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%ifdef% DisableAppLocker %rq% "HKLM\%evc%AppLocker/MSI and Script" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%AppLocker/MSI and Script" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%ifdef% DisableAppLocker %rq% "HKLM\%evc%AppLocker/Packaged app-Deployment" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%AppLocker/Packaged app-Deployment" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%ifdef% DisableAppLocker %rq% "HKLM\%evc%AppLocker/Packaged app-Execution" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%AppLocker/Packaged app-Execution" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%CodeIntegrity/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%CodeIntegrity/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%DeviceGuard/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%DeviceGuard/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-Adminless/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-Adminless/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-Audit-Configuration-Client/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-Audit-Configuration-Client/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-EnterpriseData-FileRevocationManager/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-EnterpriseData-FileRevocationManager/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-Isolation-BrokeringFileSystem/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-Isolation-BrokeringFileSystem/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-LessPrivilegedAppContainer/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-LessPrivilegedAppContainer/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-Mitigations/KernelMode" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-Mitigations/KernelMode" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-Mitigations/UserMode" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-Mitigations/UserMode" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-Netlogon/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-Netlogon/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-SPP-UX-GenuineCenter-Logging/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-SPP-UX-GenuineCenter-Logging/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-SPP-UX-Notifications/ActionCenter" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-SPP-UX-Notifications/ActionCenter" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Security-UserConsentVerifier/Audit" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Security-UserConsentVerifier/Audit" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%SecurityMitigationsBroker/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%SecurityMitigationsBroker/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%SENSE/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%SENSE/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%SenseIR/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%SenseIR/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%WDAG-PolicyEvaluator-CSP/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%WDAG-PolicyEvaluator-CSP/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%WDAG-PolicyEvaluator-GP/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%WDAG-PolicyEvaluator-GP/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%%wd%/Operational" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%%wd%/Operational" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%%wd%/WHC" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%%wd%/WHC" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%evc%Windows Firewall With Advanced Security/ConnectionSecurity" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%evc%Windows Firewall With Advanced Security/ConnectionSecurity" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
%rq% "HKLM\%smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic" /v "Type">nul 2>&1&&(set /a eventscount+=1&(%rq% "HKLM\%smw%\%cv%\WINEVT\Channels\NIS-Driver-WFP/Diagnostic" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set /a eventenabled+=1)
exit /b

:Services
%msg% "Disabling the launch of services and drivers..." "Отключение запуска служб и драйверов..."
for %%s in (Win%df% MDCoreSvc WdNisSvc Sense webthreatdefsvc webthreatdefusersvc WdNisDrv WdAiNisDrv WdBoot WdDevFlt WdFilter MsSecWfp MsSecFlt MsSecCore wtd wesp wespelam KslD) do %rq% "HKLM\%scs%\%%~s">nul 2>&1&&%ra% "HKLM\%scs%\%%~s" /v "Start" /t %dw% /d 4 /f>nul 2>&1
%ifdef% DisableAppLocker for %%s in (AppID AppIDSvc applockerfltr) do %rq% "HKLM\%scs%\%%~s">nul 2>&1&&%ra% "HKLM\%scs%\%%~s" /v "Start" /t %dw% /d 4 /f>nul 2>&1
%ifNdef% NotDisableSecHealth for %%s in (SecurityHealthService SgrmBroker SgrmAgent) do %rq% "HKLM\%scs%\%%~s">nul 2>&1&&%ra% "HKLM\%scs%\%%~s" /v "Start" /t %dw% /d 4 /f>nul 2>&1
%ifNdef% NotDisableSecHealth (%rq% "HKLM\%scs%\wscsvc">nul 2>&1)&&(%ifNdef% NotDisableWscsvc %ra% "HKLM\%scs%\wscsvc" /v "Start" /t %dw% /d 4 /f>nul 2>&1)

%rd% "HKLM\%smw% NT\%cv%\Svchost" /v "WebThreatDefense" /f>nul 2>&1
exit /b

:Block
%msg% "Blocking process launch via fake debugger..." "Блокировка запуска процессов через поддельный отладчик..."
%ra% "HKLM\%smwci%\ConfigSecurityPolicy.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\DlpUserAgent.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\%df%erbootstrapper.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\%df%erAiPlatformHost.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\%df%erAgentScan.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\%df%erSessionHelper.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MdOdrMcpFilter.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpam-d.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpam-fe.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpam-fe_bd.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpas-d.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpas-fe.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpas-fe_bd.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpav-d.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpav-fe.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpav-fe_bd.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\UpdatePlatform.amd64fre.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MpCmdRun.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MpCopyAccelerator.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\Mp%df%erCoreService.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MpDlpCmd.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MpDlpService.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\mpextms.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MpSigStub.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MsMpEng.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MsMpEngCP.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\MsSense.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\NisSrv.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\OfflineScannerShell.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SecureKernel.exe" %dbg%>nul 2>&1
%ifNdef% NotDisableSecHealth (
	%ra% "HKLM\%smwci%\SecurityHealthHost.exe" %dbg%>nul 2>&1
	%ra% "HKLM\%smwci%\SecurityHealthService.exe" %dbg%>nul 2>&1
	%ra% "HKLM\%smwci%\SecurityHealthSetup.exe" %dbg%>nul 2>&1
	%ra% "HKLM\%smwci%\SecurityHealthSystray.exe" %dbg%>nul 2>&1
	%ra% "HKLM\%smwci%\SgrmBroker.exe" %dbg%>nul 2>&1
)
%ra% "HKLM\%smwci%\SenseAP.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseAPToast.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseCM.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseCncProxy.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseGPParser.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseIdentity.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseImdsCollector.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseIR.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseNdr.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseSampleUploader.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseTVM.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\SenseCE.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\%ss%.exe" %dbg%>nul 2>&1
%ra% "HKLM\%smwci%\CHXSmartScreen.exe" %dbg%>nul 2>&1
if exist "%sysdir%MRT.exe" %ra% "HKLM\%smwci%\MRT.exe" %dbg%>nul 2>&1
%msg% "Blocking services via fake dependency..." "Блокировка сервисов через поддельную зависимость..."
for %%s in (Win%df% MDCoreSvc WdNisSvc Sense webthreatdefsvc webthreatdefusersvc WdNisDrv WdAiNisDrv WdBoot WdDevFlt WdFilter MsSecWfp MsSecFlt MsSecCore wtd wesp wespelam KslD) do call :BrokeService "%%~s"
%ifdef% DisableAppLocker for %%s in (AppID AppIDSvc applockerfltr) do call :BrokeService "%%~s"
%ifNdef% NotDisableSecHealth for %%s in (SecurityHealthService SgrmBroker SgrmAgent) do call :BrokeService "%%~s"
%ifNdef% NotDisableSecHealth (%rq% "HKLM\%scs%\wscsvc">nul 2>&1)&&(%ifNdef% NotDisableWscsvc call :BrokeService "wscsvc")
exit /b

:BrokeService
setlocal EnableDelayedExpansion
%rq% "HKLM\%scs%\%~1" >nul 2>&1 && (
	set "DependOnServiceValue="
    (%rq% "HKLM\%scs%\%~1" /v "DependOnService" 2>nul|%find% "OFF">nul 2>&1)||for /f "tokens=2,*" %%a in ('%rq% "HKLM\%scs%\%~1" /v "DependOnService" 2^>nul') do set "DependOnServiceValue=%%b"
    if not "!DependOnServiceValue!"=="" %ra% "HKLM\%scs%\%~1" /v "DependOnServiceOriginal" /t %msz% /d "!DependOnServiceValue!" /f >nul 2>&1
	%ra% "HKLM\%scs%\%~1" /v "DependOnService" /t %msz% /d "OFF" /f >nul 2>&1
)
endlocal
exit /b

:CIPolicies
%msg% "Disabling code integrity policies..." "Отключение политик целостности кода..."
set "efi="
for %%a in (Z Y X W V U T S R Q P O N M L K J I H G F E D) do (%mountvol% %%a: /L >nul 2>&1 || if not exist %%a:\nul (set "efi=%%a:"&goto :FoundFreeDiskCI))
:FoundFreeDiskCI
%ifdef% efi (
	%mountvol% %efi% /s >nul 2>&1
	md "%efi%\EFI\Microsoft\Boot\CIPolicies\%dl%d">nul 2>&1
	%ifdef% DisablePkcsPolicies move /y "%efi%\EFI\Microsoft\Boot\*.p7b" "%efi%\EFI\Microsoft\Boot\CIPolicies\%dl%d\">nul 2>&1
	move /y "%efi%\EFI\Microsoft\Boot\CIPolicies\Active\*.cip" "%efi%\EFI\Microsoft\Boot\CIPolicies\%dl%d\">nul 2>&1
	%mountvol% %efi% /d >nul 2>&1
)
md "%sysdir%CodeIntegrity\CIPolicies\%dl%d">nul 2>&1
%ifdef% DisablePkcsPolicies move /y "%sysdir%CodeIntegrity\*.p7b" "%sysdir%CodeIntegrity\CIPolicies\%dl%d\">nul 2>&1
%ifdef% DisablePkcsPolicies set "hyperv="
%ifdef% DisablePkcsPolicies %bcdedit% /enum {current}|%findstr% /i /r /c:"hypervisorlaunchtype  *Auto" /c:"hypervisorlaunchtype  *On">nul 2>&1&&set hyperv=1
%ifdef% DisablePkcsPolicies %ifdef% hyperv move /y "%sysdir%CodeIntegrity\CIPolicies\%dl%d\VbsSiPolicy.p7b" "%sysdir%CodeIntegrity\">nul 2>&1
move /y "%sysdir%CodeIntegrity\CIPolicies\Active\*.cip" "%sysdir%CodeIntegrity\CIPolicies\%dl%d\">nul 2>&1
::these two inbox policies only reside in System32 (never on EFI) and are kept active to prevent boot and Store failures
move /y "%sysdir%CodeIntegrity\CIPolicies\%dl%d\{60FD87F8-4593-44A0-91B0-2E0DA022F248}.cip" "%sysdir%CodeIntegrity\CIPolicies\Active\">nul 2>&1
move /y "%sysdir%CodeIntegrity\CIPolicies\%dl%d\{0283AC0F-FFF1-49AE-ADA1-8A933130CAD6}.cip" "%sysdir%CodeIntegrity\CIPolicies\Active\">nul 2>&1
exit /b

:BlockProcess
%ra% "HKLM\%smwci%\%~1" %dbg%>nul 2>&1
exit /b %errorlevel%

:UnBlockProcess
set "unbl=HKLM\%smwci%\%~1"
%rd% "%unbl%" /v "Debugger" /f>nul 2>&1
set "ubErr=%errorlevel%"
set "hasContent="
for /f "skip=1 delims=" %%a in ('%rq% "%unbl%" 2^>nul') do set "hasContent=1"
%ifNdef% hasContent %rd% "%unbl%" /f>nul 2>&1
set "hasContent="
exit /b %ubErr%

:RestoreCurrentUser
call :StopTelemetry
%msg% "Enabling tasks in the scheduler..." "Включение заданий в планировщике..."
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Cache Maintenance" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Cleanup" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Scheduled Scan" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Verification" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\%wd%\%wd% Update" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\AppID\%ss%Specific" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\AppID\PolicyConverter" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\AppID\VerifiedPublisherCertStoreCheck" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh" /%el%>nul 2>&1
%schtasks% /Change /TN "Microsoft\Windows\Windows Error Reporting\QueueReporting" /%el%>nul 2>&1
%msg% "Deleting tasks in the scheduler for re-disabling after updates..." "Удаление заданий в планировщике для пере-отключения после обновлений..."
%schtasks% /Query 2>nul | %findstr% /C:"ReDisabling %df%er">nul 2>&1&&(
	chcp 437 >nul 2>&1
	%psc% -c "Get-ScheduledTask -TaskPath \"\ReDisabling %df%er\*\" | Unregister-ScheduledTask -Confirm:$false">nul 2>&1
	chcp 65001 >nul 2>&1
	%schtasks% /Delete /tn "ReDisabling %df%er\Events" /f>nul 2>&1
	%schtasks% /Delete /tn "ReDisabling %df%er\Tasks" /f>nul 2>&1
	%schtasks% /Delete /tn "ReDisabling %df%er" /f>nul 2>&1  )
del /f /q "%sysdir%Re%dl%%df%er.cmd">nul 2>&1        
%msg% "Restore default setting for current user..." "Восстановление настроек по умолчанию для текущего пользователя..."
%rd% "HKCU\%shs%" /v "AppAndBrowser_Edge%ss%Off" /f>nul 2>&1
%rd% "HKCU\%shs%" /v "AppAndBrowser_Pua%ss%Off" /f>nul 2>&1
%rd% "HKCU\%shs%" /v "AppAndBrowser_StoreApps%ss%Off" /f>nul 2>&1
%rd% "HKCU\%ah%" /v "%el%WebContentEvaluation" /f>nul 2>&1
%rd% "HKCU\%ah%" /v "PreventOverride" /f>nul 2>&1
%rd% "HKCU\%ntf%" /v "%el%d" /f>nul 2>&1
%rd% "HKCU\%att%" /v "SaveZoneInformation" /f>nul 2>&1
%rd% "HKCU\%att%" /v "HideZoneInfoOnProperties" /f>nul 2>&1
%rd% "HKCU\%att%" /v "ScanWithAntiVirus" /f>nul 2>&1
%rd% "HKCU\%smw%\%cv%\Policies\Associations" /v "DefaultFileTypeRisk" /f>nul 2>&1
%rd% "HKCU\%spm%\Edge" /v "%ss%%el%d" /f>nul 2>&1
%rd% "HKCU\%spm%\Edge" /v "%ss%Pua%el%d" /f>nul 2>&1
%rd% "HKCU\%spm%\Edge" /v "PreventOverride" /f>nul 2>&1
%ra% "HKCU\Software\Microsoft\Edge\%ss%%el%d" /ve /t %dw%  /d 1 /f>nul 2>&1
%ra% "HKCU\Software\Microsoft\Edge\%ss%Pua%el%d" /ve /t %dw%  /d 1 /f>nul 2>&1
%rd% "HKCU\%spm%\Windows\%cv%\Internet Settings\Zones\3" /v "180F" /f>nul 2>&1
%rd% "HKCU\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3" /v "180F" /f>nul 2>&1
for /f "tokens=7 delims=\" %%a in ('%rq% "%plist%" 2^>nul ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-" ^| %findstr% /I /R /V "\.bak$"') do (
	%rd% "HKU\%%a\%shs%" /v "AppAndBrowser_Edge%ss%Off" /f>nul 2>&1
	%rd% "HKU\%%a\%shs%" /v "AppAndBrowser_Pua%ss%Off" /f>nul 2>&1
	%rd% "HKU\%%a\%shs%" /v "AppAndBrowser_StoreApps%ss%Off" /f>nul 2>&1
	%rd% "HKU\%%a\%ah%" /v "%el%WebContentEvaluation" /f>nul 2>&1
	%rd% "HKU\%%a\%ah%" /v "PreventOverride" /f>nul 2>&1
	%rd% "HKU\%%a\%ntf%" /v "%el%d" /f>nul 2>&1
	%rd% "HKU\%%a\%att%" /v "SaveZoneInformation" /f>nul 2>&1
	%rd% "HKU\%%a\%att%" /v "HideZoneInfoOnProperties" /f>nul 2>&1
	%rd% "HKU\%%a\%att%" /v "ScanWithAntiVirus" /f>nul 2>&1
	%rd% "HKU\%%a\%smw%\%cv%\Policies\Associations" /v "DefaultFileTypeRisk" /f>nul 2>&1
	%rd% "HKU\%%a\%spm%\Edge" /v "%ss%%el%d" /f>nul 2>&1
	%rd% "HKU\%%a\%spm%\Edge" /v "%ss%Pua%el%d" /f>nul 2>&1
	%rd% "HKU\%%a\%spm%\Edge" /v "PreventOverride" /f>nul 2>&1
	%ra% "HKU\%%a\Software\Microsoft\Edge\%ss%%el%d" /ve /t %dw%  /d 1 /f>nul 2>&1
	%ra% "HKU\%%a\Software\Microsoft\Edge\%ss%Pua%el%d" /ve /t %dw%  /d 1 /f>nul 2>&1
	%rd% "HKU\%%a\%spm%\Windows\%cv%\Internet Settings\Zones\3" /v "180F" /f>nul 2>&1
	%rd% "HKU\%%a\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3" /v "180F" /f>nul 2>&1
)
%rq% "HKU\DefaultUser">nul 2>&1 && (
	%rd% "HKU\DefaultUser\%shs%" /v "AppAndBrowser_Edge%ss%Off" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%shs%" /v "AppAndBrowser_Pua%ss%Off" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%shs%" /v "AppAndBrowser_StoreApps%ss%Off" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%ah%" /v "%el%WebContentEvaluation" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%ah%" /v "PreventOverride" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%ntf%" /v "%el%d" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%att%" /v "SaveZoneInformation" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%att%" /v "HideZoneInfoOnProperties" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%att%" /v "ScanWithAntiVirus" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%smw%\%cv%\Policies\Associations" /v "DefaultFileTypeRisk" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%spm%\Edge" /v "%ss%%el%d" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%spm%\Edge" /v "%ss%Pua%el%d" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%spm%\Edge" /v "PreventOverride" /f>nul 2>&1
	%ra% "HKU\DefaultUser\Software\Microsoft\Edge\%ss%%el%d" /ve /t %dw%  /d 1 /f>nul 2>&1
	%ra% "HKU\DefaultUser\Software\Microsoft\Edge\%ss%Pua%el%d" /ve /t %dw%  /d 1 /f>nul 2>&1
	%rd% "HKU\DefaultUser\%spm%\Windows\%cv%\Internet Settings\Zones\3" /v "180F" /f>nul 2>&1
	%rd% "HKU\DefaultUser\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3" /v "180F" /f>nul 2>&1
)
%msg% "Enabling UWP apps..." "Включение UWP приложений..."
call :UnBlockUWP chxapp
call :UnBlockUWP sechealth
if exist "%save%MySecurityDefaults.reg" %reg% import "%save%MySecurityDefaults.reg">nul 2>&1
exit /b

:Restore
%msg% "Restore default setting for system..." "Восстановление настроек по умолчанию для всей системы..."
set ForRestore=1
%msg% "Generation of auxiliary policy lists..." "Генерация вспомогательных списков политик..."
call :ApplyPol
call :UserPolList
call :MachinePolList
%msg% "Processing GroupPolicy\User\Registry.pol..." "Обработка GroupPolicy\User\Registry.pol..."
set PolWork=Del
set "PolIn=%up%"
set "PolOut=%sysdir%GroupPolicy\User\Registry.pol"
chcp 437 >nul 2>&1
%psc% -f "%PolFile%">nul 2>&1
chcp 65001 >nul 2>&1
%msg% "Processing GroupPolicy\Machine\Registry.pol..." "Обработка GroupPolicy\Machine\Registry.pol..."
set "PolIn=%mp%"
set "PolOut=%sysdir%GroupPolicy\Machine\Registry.pol"
chcp 437 >nul 2>&1
%psc% -f "%PolFile%">nul 2>&1
chcp 65001 >nul 2>&1
del /f /q "%PolFile%">nul 2>&1
set "PolFile="
del /f /q "%up%">nul 2>&1
del /f /q "%mp%">nul 2>&1
if exist "%save%GroupPolicy\Machine\Registry.pol" copy /b /y "%save%GroupPolicy\Machine\Registry.pol" "%sysdir%GroupPolicy\Machine\Registry.pol">nul 2>&1
if exist "%save%GroupPolicy\User\Registry.pol" copy /b /y "%save%GroupPolicy\User\Registry.pol" "%sysdir%GroupPolicy\User\Registry.pol">nul 2>&1
%ifNdef% SAFEBOOT_OPTION (if exist "%gpupdate%" (%msg% "Updating policy..." "Обновление политик...")&("%gpupdate%" /force>nul 2>&1||"%gpupdate%" /force>nul 2>&1)) else (if exist "%gpupdate%" %ra% "HKLM\%smw%\%cv%\RunOnce" /v "gpupdate" /t %sz% /d "%gpupdate% /force" /f>nul 2>&1)
set "HidePath=HKLM\%smw%\%cv%\Policies\Explorer"
set "SettingsPageVisibility="
for /f "tokens=2*" %%a in ('%rq% "%HidePath%" /v "SettingsPageVisibility" 2^>nul') do set "SettingsPageVisibility=%%b"
%ifNdef% SettingsPageVisibility goto :SkipRestoreVisibility
echo "%SettingsPageVisibility%"|%find% /i "windows%df%er">nul 2>&1||goto :SkipRestoreVisibility
echo "%SettingsPageVisibility%"|%find% /i "showonly:">nul 2>&1&&goto :SkipRestoreVisibility
set "SettingsPageVisibility=%SettingsPageVisibility:windowsdefender;=%"
set "SettingsPageVisibility=%SettingsPageVisibility:;windowsdefender=%"
set "SettingsPageVisibility=%SettingsPageVisibility:windowsdefender=%"
if "%SettingsPageVisibility%"=="hide:" set "SettingsPageVisibility="
if defined SettingsPageVisibility (%ra% "%HidePath%" /v "SettingsPageVisibility" /t %sz% /d "%SettingsPageVisibility%" /f>nul 2>&1) else (%rd% "%HidePath%" /v "SettingsPageVisibility" /f>nul 2>&1)
:SkipRestoreVisibility
%ra% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /ve /t %sz% /d "%ss%" /f>nul 2>&1
%ra% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /v "AppID" /t %sz% /d "{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /f>nul 2>&1
%ra% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\InProcServer32" /ve /t %sz% /d "%windir%\System32\%ss%ps.dll" /f>nul 2>&1
%ra% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\InProcServer32" /v "ThreadingModel" /t %sz% /d "Both" /f>nul 2>&1
%ra% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\LocalServer32" /ve /t %sz% /d "%windir%\System32\%ss%.exe" /f>nul 2>&1
%ifNdef% ProgramFiles(x86) goto :SkipRestoreSmartScreen
%ra% "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /ve /t %sz% /d "%ss%" /f>nul 2>&1
%ra% "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /v "AppID" /t %sz% /d "{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}" /f>nul 2>&1
%ra% "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\InProcServer32" /ve /t %sz% /d "%windir%\SysWOW64\%ss%ps.dll" /f>nul 2>&1
%ra% "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\InProcServer32" /v "ThreadingModel" /t %sz% /d "Both" /f>nul 2>&1
%ra% "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\LocalServer32" /ve /t %sz% /d "%windir%\SysWOW64\%ss%.exe" /f>nul 2>&1
:SkipRestoreSmartScreen
%rd% "HKLM\%scl%\exefile\shell\open" /v "No%ss%" /f>nul 2>&1
%rd% "HKLM\%scl%\exefile\shell\runas" /v "No%ss%" /f>nul 2>&1
%rd% "HKLM\%scl%\exefile\shell\runasuser" /v "No%ss%" /f>nul 2>&1
%rd% "HKLM\SOFTWARE\Microsoft\RemovalTools\MpGears" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Device security" /v "UILockdown" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Notifications" /v "%dl%EnhancedNotifications" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Virus and threat protection" /v "FilesBlockedNotification%dl%d" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Virus and threat protection" /v "NoActionNotification%dl%d" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Virus and threat protection" /v "SummaryNotification%dl%d" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Systray" /v "HideSystray" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\App and Browser protection" /v "UILockdown" /f>nul 2>&1
%rd% "HKLM\%smwd% Security Center\Virus and threat protection" /v "UILockdown" /f>nul 2>&1
%rd% "HKLM\%smwd%" /v "%dl%AntiSpyware" /f>nul 2>&1
%rd% "HKLM\%smwd%" /v "%dl%AntiVirus" /f>nul 2>&1
%ra% "HKLM\%smwd%" /v "HybridMode%el%d" %d1%>nul 2>&1
%ra% "HKLM\%smwd%" /v "IsServiceRunning" %d1%>nul 2>&1
%ra% "HKLM\%smwd%" /v "ProductStatus" %d0%>nul 2>&1
%ra% "HKLM\%smwd%" /v "ProductType" /t %dw% /d "2" /f>nul 2>&1
%ra% "HKLM\%smwd%" /v "PUAProtection" %d1%>nul 2>&1
%ra% "HKLM\%smwd%" /v "SmartLockerMode" %d1%>nul 2>&1
%ra% "HKLM\%smwd%" /v "VerifiedAndReputableTrustMode%el%d" %d1%>nul 2>&1
%ra% "HKLM\%smwd%" /v "SacLearningModeSwitch" %d0%>nul 2>&1
%rq% "HKLM\%smwd%\CoreService">nul 2>&1||goto :SkipRestoreCoreService
%ra% "HKLM\%smwd%\CoreService" /v "%dl%CoreService1DSTelemetry" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\CoreService" /v "%dl%CoreServiceECSIntegration" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\CoreService" /v "Md%dl%ResController" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\CoreService" /v "Md%el%CoreSvcRemediation" %d1%>nul 2>&1
:SkipRestoreCoreService
%rq% "HKLM\%smwd%\Device Control">nul 2>&1&&%ra% "HKLM\%smwd%\Device Control" /v "WddState" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "%el%CACS" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "%el%WdAiNiDrv" %d0%>nul 2>&1
%rd% "HKLM\%smwd%\Features" /v "Protection" /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "TamperProtection" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "TamperProtectionSource" /t %dw% /d "5" /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "MpPlatformKillbitsFromEngine" /t REG_BINARY /d "0000000400000000" /f>nul 2>&1
%ra% "HKLM\%smwd%\Features" /v "MpCapability" /t REG_BINARY /d "ff01000000000000" /f>nul 2>&1
%rq% "HKLM\%ecs%">nul 2>&1||goto :SkipRestoreEcsConfigs
%ra% "HKLM\%ecs%" /v "%el%AdsSymlinkMitigation_MpRamp" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "%el%BmProcessInfoMetastoreMaintenance_MpRamp" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "%el%CIWorkaroundOnCFA%el%d_MpRamp" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Md%dl%ResController" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%dl%PropBagNotification" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%dl%ResourceMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%el%NoMetaStoreProcessInfoContainer" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "Mp%el%PurgeHipsCache" %d1%>nul 2>&1
%rd% "HKLM\%ecs%" /v "MpFC_AdvertiseLogonMinutesFeature" /f>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_%el%CommonMetricsEvents" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_%el%ImpersonationOnNetworkResourceScan" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_%el%PersistedScanV2" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Kernel_%el%FolderGuardOnPostCreate" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Kernel_SystemIoRequestWorkOnBehalfOf" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Md%dl%1ds" %d0%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Md%el%CoreService" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpFC_Rtp%el%%df%erConfigMonitoring" %d1%>nul 2>&1
%ra% "HKLM\%ecs%" /v "MpForceDllHostScanExeOnOpen" %d1%>nul 2>&1
:SkipRestoreEcsConfigs
%rd% "HKLM\%smwd%\%rtp%" /v "%dl%AsyncScanOnOpen" /f>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%RealtimeMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "Dpa%dl%d" %d0%>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "AvgCPULoadFactor" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%ArchiveScanning" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%EmailScanning" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%RemovableDriveScanning" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%ScanningMappedNetworkDrivesForFullScan" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%ScanningNetworkFiles" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "LowCpuPriority" /f>nul 2>&1
%rd% "HKLM\%smwd%\Signature Updates" /v "%dl%DefaultSigs" /f>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "MAPSconcurrency" %d1%>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "SpyNetReporting" /t %dw% /d "2" /f>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "SpyNetReportingLocation" /t %sz% /d "SOAP:https://wdcp.microsoft.com/WdCpSrvc.asmx SOAP:https://wdcpalt.microsoft.com/WdCpSrvc.asmx REST:https://wdcp.microsoft.com/wdcp.svc/submitReport REST:https://wdcpalt.microsoft.com/wdcp.svc/submitReport BOND:https://wdcp.microsoft.com/wdcp.svc/bond/submitreport BOND:https://wdcpalt.microsoft.com/wdcp.svc/bond/submitreport" /f>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "SubmitSamplesConsent" %d1%>nul 2>&1
%rd% "HKLM\%wdeg%\ASR" /v "%el%ASRConsumers" /f>nul 2>&1
%rd% "HKLM\%wdeg%\Controlled Folder Access" /v "%el%ControlledFolderAccess" /f>nul 2>&1
%rd% "HKLM\%wdeg%\Network Protection" /v "%el%NetworkProtection" /f>nul 2>&1
%rd% "HKLM\%smwci%\ConfigSecurityPolicy.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\DlpUserAgent.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\%df%erbootstrapper.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpam-d.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpam-fe.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpam-fe_bd.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpas-d.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpas-fe.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpas-fe_bd.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpav-d.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpav-fe.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpav-fe_bd.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\UpdatePlatform.amd64fre.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MpCmdRun.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MpCopyAccelerator.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\Mp%df%erCoreService.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MpDlpCmd.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MpDlpService.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\mpextms.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MpSigStub.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MsMpEng.exe" /v "Debugger" /f>nul 2>&1
%rd% "HKLM\%smwci%\MsMpEngCP.exe" /v "Debugger" /f>nul 2>&1
%rd% "HKLM\%smwci%\MsSense.exe" /v "Debugger" /f>nul 2>&1
%rd% "HKLM\%smwci%\NisSrv.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\OfflineScannerShell.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SecureKernel.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SecurityHealthHost.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SecurityHealthService.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SecurityHealthSystray.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseAP.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseAPToast.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseCM.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseGPParser.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseIdentity.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseImdsCollector.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseIR.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseNdr.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseSampleUploader.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseTVM.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseCE.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SenseCncProxy.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SgrmBroker.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\SecurityHealthSetup.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\%ss%.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\CHXSmartScreen.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\%df%erAiPlatformHost.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\%df%erAgentScan.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\%df%erSessionHelper.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MdOdrMcpFilter.exe" /f>nul 2>&1
%rd% "HKLM\%smwci%\MRT.exe" /v "Debugger" /f>nul 2>&1
%ra% "HKLM\%smw% NT\%cv%\Svchost" /v "WebThreatDefense" /t %msz% /d "webthreatdefsvc" /f>nul 2>&1
for %%s in (Win%df% MDCoreSvc WdNisSvc Sense SgrmBroker webthreatdefsvc webthreatdefusersvc WdNisDrv WdAiNisDrv WdBoot WdDevFlt WdFilter SgrmAgent MsSecWfp MsSecFlt MsSecCore wtd wesp wespelam KslD AppID AppIDSvc applockerfltr wscsvc SecurityHealthService) do call :UnBrokeService "%%~s"
%rd% "HKLM\%ah%" /v "%el%WebContentEvaluation" /f>nul 2>&1
%rd% "HKLM\%smw%\%cv%\Explorer" /v "Aic%el%d" /f>nul 2>&1
%rd% "HKLM\%smw%\%cv%\Explorer" /v "%ss%%el%d" /f>nul 2>&1
%ra% "HKLM\%smw%\%cv%\Explorer\StartupApproved\Run" /v "SecurityHealth" /t REG_BINARY /d "040000000000000000000000" /f>nul 2>&1
%rd% "HKLM\%ntf%" /f>nul 2>&1
%ra% "HKLM\%smw%\%cv%\Run" /v "SecurityHealth" /t REG_EXPAND_SZ /d "%%windir%%\system32\SecurityHealthSystray.exe" /f>nul 2>&1
%rd% "HKLM\%smw%\%cv%\Run\Autoruns%dl%d" /v "SecurityHealth" /f>nul 2>&1
%ra% "HKLM\%smw%\%cv%\Shell Extensions\Approved" /v "{09A47860-11B0-4DA5-AFA5-26D86198A780}" /t %sz% /d "EPP" /f>nul 2>&1
%rd% "HKLM\%smw%\%cv%\Shell Extensions\Blocked" /v "{09A47860-11B0-4DA5-AFA5-26D86198A780}" /f>nul 2>&1
%ra% "HKLM\%evc%%wd%/Operational" /v "%el%d" %d1%>nul 2>&1
%ra% "HKLM\%evc%%wd%/WHC" /v "%el%d" %d1%>nul 2>&1
%rd% "HKLM\SOFTWARE\Microsoft\MicrosoftEdge\PhishingFilter" /f>nul 2>&1
%rd% "HKLM\%wsc%" /f>nul 2>&1
%rd% "HKLM\%spmwd%" /f>nul 2>&1
%rd% "HKLM\%spm%\Edge" /v "%ss%%el%d" /f>nul 2>&1
%rd% "HKLM\%spm%\Edge" /v "%ss%Pua%el%d" /f>nul 2>&1
%rd% "HKLM\%spm%\Edge" /v "PreventOverride" /f>nul 2>&1
%rd% "HKLM\%spm%\MicrosoftEdge\PhishingFilter" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\DeviceGuard" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\System" /v "RunAsPPL" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\System" /v "%el%%ss%" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\System" /v "Shell%ss%Level" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\WTDS\Components" /f>nul 2>&1
%rd% "HKLM\%wtds%\FeatureFlags" /v "BlockUxDisabled" /f>nul 2>&1
%rd% "HKLM\%wtds%\FeatureFlags" /v "TelemetryCalls%el%d" /f>nul 2>&1
%ra% "HKLM\%scs%\ConDrv" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rd% "HKLM\%scc%\CI\State" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "%el%VirtualizationBasedSecurity" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "Locked" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "RequirePlatformSecurityFeatures" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "RequireMicrosoftSignedBootChain" /f>nul 2>&1
%rd% "HKLM\%sccd%\Scenarios\CredentialGuard" /f>nul 2>&1
%rd% "HKLM\%hvci%" /f>nul 2>&1
%rd% "HKLM\%sccd%\Scenarios\KernelShadowStacks" /f>nul 2>&1
%rd% "HKLM\%sccd%\Scenarios\SystemGuard" /f>nul 2>&1
%rd% "HKLM\%sccd%\Capabilities" /f>nul 2>&1
%ra% "HKLM\%scc%\Ubpm" /v "CriticalMaintenance_%df%erCleanup" /t %sz% /d "NT Task\Microsoft\Windows\%wd%\%wd% Cleanup" /f>nul 2>&1
%ra% "HKLM\%scc%\Ubpm" /v "CriticalMaintenance_%df%erVerification" /t %sz% /d "NT Task\Microsoft\Windows\%wd%\%wd% Verification" /f>nul 2>&1
%ra% "HKLM\%scc%\WMI\Autologger\%df%erApiLogger" /v "Start" %d1%>nul 2>&1
%ra% "HKLM\%scc%\WMI\Autologger\%df%erAuditLogger" /v "Start" %d1%>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Allow_In" /t %sz% /d "v2.0|Action=Allow|Dir=In|App=%%SystemRoot%%\system32\svchost.exe|Svc=WebThreatDefSvc|LPort=443|Protocol=6|Name=Allow WebThreatDefSvc to receive from port 443|" /f>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Allow_Out" /t %sz% /d "v2.0|Action=Allow|Dir=Out|App=%%SystemRoot%%\system32\svchost.exe|Svc=WebThreatDefSvc|RPort=443|Protocol=6|Name=Allow WebThreatDefSvc to send to port 443|" /f>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Block_In" /t %sz% /d "v2.0|Action=Block|Dir=In|App=%%SystemRoot%%\system32\svchost.exe|Svc=WebThreatDefSvc|Name=Block inbound traffic to WebThreatDefSvc|" /f>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "WebThreatDefSvc_Block_Out" /t %sz% /d "v2.0|Action=Block|Dir=Out|App=%%SystemRoot%%\system32\svchost.exe|Svc=WebThreatDefSvc|Name=Block outbound traffic to WebThreatDefSvc|" /f>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "Windows%df%er-1" /t %sz% /d "v2.0|Action=Allow|Active=TRUE|Dir=Out|Protocol=6|App=%%ProgramFiles%%\%wd%\MsMpEng.exe|Svc=Win%df%|Name=Allow Out TCP traffic from Win%df%|" /f>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "Windows%df%er-2" /t %sz% /d "v2.0|Action=Block|Active=TRUE|Dir=In|App=%%ProgramFiles%%\%wd%\MsMpEng.exe|Svc=Win%df%|Name=Block All In traffic to Win%df%|" /f>nul 2>&1
%ra% "HKLM\%scs%\SharedAccess\Parameters\FirewallPolicy\RestrictedServices\Static\System" /v "Windows%df%er-3" /t %sz% /d "v2.0|Action=Block|Active=TRUE|Dir=Out|App=%%ProgramFiles%%\%wd%\MsMpEng.exe|Svc=Win%df%|Name=Block All Out traffic from Win%df%|" /f>nul 2>&1
%rq% "HKLM\%scs%\MDCoreSvc">nul 2>&1&&%ra% "HKLM\%scs%\MDCoreSvc" /v "Start" /t %dw% /d 2 /f>nul 2>&1
%rq% "HKLM\%scs%\MsSecCore">nul 2>&1&&%ra% "HKLM\%scs%\MsSecCore" /v "Start" %d0%>nul 2>&1
%rq% "HKLM\%scs%\MsSecFlt">nul 2>&1&&%ra% "HKLM\%scs%\MsSecFlt" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\MsSecWfp">nul 2>&1&&%ra% "HKLM\%scs%\MsSecWfp" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\SecurityHealthService">nul 2>&1&&%ra% "HKLM\%scs%\SecurityHealthService" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\Sense">nul 2>&1&&%ra% "HKLM\%scs%\Sense" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\SgrmAgent">nul 2>&1&&%ra% "HKLM\%scs%\SgrmAgent" /v "Start" %d0%>nul 2>&1
%rq% "HKLM\%scs%\SgrmBroker">nul 2>&1&&%ra% "HKLM\%scs%\SgrmBroker" /v "Start" /t %dw% /d 2 /f>nul 2>&1
%rq% "HKLM\%scs%\WdBoot">nul 2>&1&&(%ra% "HKLM\%scs%\WdBoot" /v "Start" %d0%>nul 2>&1&%ra% "HKLM\%scs%\WdBoot" /v "Group" /t %sz% /d "Early-Launch" /f>nul 2>&1&%ra% "HKLM\%scs%\WdBoot" /v "ImagePath" /t REG_EXPAND_SZ /d "system32\drivers\wd\WdBoot.sys" /f>nul 2>&1)
%rq% "HKLM\%scs%\WdDevFlt">nul 2>&1&&%ra% "HKLM\%scs%\WdDevFlt" /v "Start" %d0%>nul 2>&1
%rq% "HKLM\%scs%\WdFilter">nul 2>&1&&(%ra% "HKLM\%scs%\WdFilter" /v "Start" %d0%>nul 2>&1&%ra% "HKLM\%scs%\WdFilter" /v "ImagePath" /t REG_EXPAND_SZ /d "system32\drivers\wd\WdFilter.sys" /f>nul 2>&1)
%rq% "HKLM\%scs%\WdFilter\Instances\WdFilter Instance">nul 2>&1&&%ra% "HKLM\%scs%\WdFilter\Instances\WdFilter Instance" /v "Altitude" /t %sz% /d "328010" /f>nul 2>&1
%rq% "HKLM\%scs%\WdNisDrv">nul 2>&1&&%ra% "HKLM\%scs%\WdNisDrv" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\WdAiNisDrv">nul 2>&1&&%ra% "HKLM\%scs%\WdAiNisDrv" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\WdNisSvc">nul 2>&1&&%ra% "HKLM\%scs%\WdNisSvc" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\webthreatdefsvc">nul 2>&1&&%ra% "HKLM\%scs%\webthreatdefsvc" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\webthreatdefusersvc">nul 2>&1&&%ra% "HKLM\%scs%\webthreatdefusersvc" /v "Start" /t %dw% /d 2 /f>nul 2>&1
%rq% "HKLM\%scs%\Win%df%">nul 2>&1&&(%ra% "HKLM\%scs%\Win%df%" /v "Start" /t %dw% /d 2 /f>nul 2>&1&%rd% "HKLM\%scs%\Win%df%" /v "TamperProtection" /f>nul 2>&1)
%rq% "HKLM\%scs%\wscsvc">nul 2>&1&&%ra% "HKLM\%scs%\wscsvc" /v "Start" /t %dw% /d 2 /f>nul 2>&1
%rq% "HKLM\%scs%\wtd">nul 2>&1&&%ra% "HKLM\%scs%\wtd" /v "Start" /t %dw% /d 2 /f>nul 2>&1
%rq% "HKLM\%scs%\wesp">nul 2>&1&&%ra% "HKLM\%scs%\wesp" /v "Start" %d0%>nul 2>&1
%rq% "HKLM\%scs%\wespelam">nul 2>&1&&%ra% "HKLM\%scs%\wespelam" /v "Start" %d0%>nul 2>&1
%rq% "HKLM\%scs%\KslD">nul 2>&1&&%ra% "HKLM\%scs%\KslD" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\AppID">nul 2>&1&&%ra% "HKLM\%scs%\AppID" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\AppIDSvc">nul 2>&1&&%ra% "HKLM\%scs%\AppIDSvc" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%rq% "HKLM\%scs%\applockerfltr">nul 2>&1&&%ra% "HKLM\%scs%\applockerfltr" /v "Start" /t %dw% /d 3 /f>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "Service%el%d" %d1%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "NotifyUnsafeApp" %d1%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "NotifyPasswordReuse" %d1%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "NotifyMalicious" %d1%>nul 2>&1
%ra% "HKLM\%wtds%\Components" /v "CaptureThreatWindow" %d1%>nul 2>&1
%rd% "HKLM\%spm%\Windows\WTDS" /f>nul 2>&1
%rd% "HKLM\%spm%\MRT" /f>nul 2>&1
%rd% "HKLM\%smw%\%cv%\Policies\System\Audit" /v "ProcessCreationIncludeCmdLine_%el%d" /f>nul 2>&1
%rd% "HKLM\System\CurrentControlSet\Policies\EarlyLaunch" /f>nul 2>&1
%rd% "HKLM\%smw%\Windows Error Reporting" /v "%dl%d" /f>nul 2>&1
%rd% "HKLM\%smw%Mitigation" /f>nul 2>&1
%rd% "HKLM\%scc%\Session Manager\kernel" /v "MitigationAuditOptions" /f>nul 2>&1
%rd% "HKLM\%scc%\Session Manager\kernel" /v "MitigationOptions" /f>nul 2>&1
%rd% "HKLM\%scc%\Session Manager\kernel" /v "KernelSEHOP%el%d" /f>nul 2>&1
%rd% "HKLM\%scc%\Session Manager\kernel" /v "%dl%ExceptionChainValidation" /f>nul 2>&1
%rd% "HKLM\%scc%\SCMConfig" /v "%el%SvchostMitigationPolicy" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\%cv%\Internet Settings\Zones\3" /v "180F" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\%cv%\Internet Settings\Lockdown_Zones\3" /v "180F" /f>nul 2>&1
%rd% "HKLM\%smwd%\Threats\ThreatTypeDefaultAction" /f>nul 2>&1
%rd% "HKLM\%smwd%\Threats\ThreatSeverityDefaultAction" /f>nul 2>&1
%rq% "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off">nul 2>&1&&%reg% copy "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" "HKLM\%scc%\SafeBoot\Minimal\Win%df%" /s /f>nul 2>&1
%rd% "HKLM\%scc%\SafeBoot\Minimal\Win%df%_off" /f>nul 2>&1
%rd% "HKLM\%smpd%" /f>nul 2>&1
%rd% "HKLM\%smps%" /f>nul 2>&1
%rd% "HKLM\%smpm%\%ss%" /f>nul 2>&1
%rd% "HKLM\%att%" /v "ScanWithAntiVirus" /f>nul 2>&1
%rq% "HKLM\%scc%\WMI\Autologger\SenseAuditLogger">nul 2>&1&&%ra% "HKLM\%scc%\WMI\Autologger\SenseAuditLogger" /v "Start" %d1%>nul 2>&1
%rq% "HKLM\%ecs%">nul 2>&1&&%ra% "HKLM\%ecs%" /v "MpFC_%el%AiPlatform" %d1%>nul 2>&1
%rd% "HKLM\%smwd%\Features" /v "TDTFeature%el%d" /f>nul 2>&1
%rd% "HKLM\%smwd%\%rtp%" /v "AiAgentProtection" /f>nul 2>&1
%rd% "HKLM\%smwd%\%rtp%" /v "AiAgentNetworkInspection" /f>nul 2>&1
%rd% "HKLM\%smwd%\%rtp%" /v "%dl%AntiSpywareRealtimeProtection" /f>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%BehaviorMonitoring" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%IOAVProtection" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%OnAccessProtection" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%ScriptScanning" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%IntrusionPreventionSystem" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%RawWriteNotification" %d0%>nul 2>&1
%ra% "HKLM\%smwd%\%rtp%" /v "%dl%ScanOnRealtime%el%" %d0%>nul 2>&1
%rd% "HKLM\%smwd%\%rtp%" /v "Oobe%el%RtpAndSigUpdate" /f>nul 2>&1
%rd% "HKLM\%smwd%\MpEngine" /v "MpCloudBlockLevel" /f>nul 2>&1
%rd% "HKLM\%smwd%\MpEngine" /v "MpBafsExtendedTimeout" /f>nul 2>&1
%rd% "HKLM\%smwd%\MpEngine" /v "%el%FileHashComputation" /f>nul 2>&1
%ra% "HKLM\%smwd%\Spynet" /v "%dl%BlockAtFirstSeen" %d0%>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%CatchupFullScan" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%CatchupQuickScan" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%Heuristics" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%PackedExeScanning" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%ReparsePointScanning" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "%dl%RestorePoint" /f>nul 2>&1
%rd% "HKLM\%smwd%\Scan" /v "CheckForSignaturesBeforeRunningScan" /f>nul 2>&1
%rd% "HKLM\%smwd%\Signature Updates" /v "%dl%ScanOnUpdate" /f>nul 2>&1
%rd% "HKLM\%smwd%\Signature Updates" /v "%dl%ScheduledSignatureUpdateOnBattery" /f>nul 2>&1
%rd% "HKLM\%smwd%\Signature Updates" /v "%dl%UpdateOnStartupWithoutEngine" /f>nul 2>&1
%rd% "HKLM\%smwd%\Quarantine" /v "PurgeItemsAfterDelay" /f>nul 2>&1
%rd% "HKLM\%smwd%\Exclusions" /v "%dl%AutoExclusions" /f>nul 2>&1
%rd% "HKLM\%smwd%\UX Configuration" /v "%dl%PrivacyMode" /f>nul 2>&1
%rd% "HKLM\%smwd%\UX Configuration" /v "AllowNonAdminFunctionality" /f>nul 2>&1
%rd% "HKLM\SOFTWARE\WOW6432Node\Microsoft\%wd%" /v "%dl%AntiSpyware" /f>nul 2>&1
%rq% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%">nul 2>&1 && (
	for /f "tokens=2 delims={}" %%a in ('%rq% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /v "DisabledCLSID" 2^>nul ^| %find% "{"') do %ra% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /ve /t %sz% /d "{%%a}" /f>nul 2>&1
	(%rq% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /ve 2>nul|%find% "{">nul 2>&1)||%ra% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /ve /t %sz% /d "{C0E13E61-0CC6-11d1-BBB6-0060978B2AE6}" /f>nul 2>&1
	%rd% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /v "DisabledCLSID" /f>nul 2>&1
	%ra% "HKLM\%smw%\%cv%\Explorer\VolumeCaches\%wd%" /v "Autorun" %d1%>nul 2>&1
)
%rq% "HKLM\SOFTWARE\Microsoft\AMSI\Providers">nul 2>&1&&%ra% "HKLM\SOFTWARE\Microsoft\AMSI\Providers\{2781761E-28E0-4109-99FE-B9D127C57AFE}" /f>nul 2>&1
%rq% "HKLM\SOFTWARE\Microsoft\AMSI\Providers2">nul 2>&1&&%ra% "HKLM\SOFTWARE\Microsoft\AMSI\Providers2\{2781761E-28E0-4109-99FE-B9D127C57AFE}" /f>nul 2>&1
%rq% "HKLM\SOFTWARE\Microsoft\AMSI\UacProviders">nul 2>&1&&%ra% "HKLM\SOFTWARE\Microsoft\AMSI\UacProviders\{2781761E-28E2-4109-99FE-B9D127C57AFE}" /f>nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "foreach($p in @('%scl%\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}\InprocServer32','SOFTWARE\WOW6432Node\Classes\CLSID\{2781761E-28E0-4109-99FE-B9D127C57AFE}\InprocServer32')){$k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($p,$true);if($k){$v=$k.GetValue('DisabledPath',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames);if($v){$t=$k.GetValueKind('DisabledPath');$k.SetValue('',$v,$t);$k.DeleteValue('DisabledPath',$false)};$k.Close()}}">nul 2>&1
chcp 65001 >nul 2>&1
call :EventsWork 1
%msg% "Restore code integrity policies..." "Восстановление политик целостности кода..."
set "efi="
for %%a in (Z Y X W V U T S R Q P O N M L K J I H G F E D) do (%mountvol% %%a: /L >nul 2>&1 || if not exist %%a:\nul (set "efi=%%a:"&goto :FoundFreeDiskRestore))
:FoundFreeDiskRestore
%ifdef% efi (
	%mountvol% %efi% /s >nul 2>&1
	move /y "%efi%\EFI\Microsoft\Boot\CIPolicies\%dl%d\*.p7b" "%efi%\EFI\Microsoft\Boot\" >nul 2>&1
	move /y "%efi%\EFI\Microsoft\Boot\CIPolicies\%dl%d\*.cip" "%efi%\EFI\Microsoft\Boot\CIPolicies\Active\" >nul 2>&1
	rd /s /q "%efi%\EFI\Microsoft\Boot\CIPolicies\%dl%d">nul 2>&1
	%mountvol% %efi% /d >nul 2>&1
)
move /y "%sysdir%CodeIntegrity\CIPolicies\%dl%d\*.p7b" "%sysdir%CodeIntegrity\" >nul 2>&1
move /y "%sysdir%CodeIntegrity\CIPolicies\%dl%d\*.cip" "%sysdir%CodeIntegrity\CIPolicies\Active\" >nul 2>&1
rd /s /q "%sysdir%CodeIntegrity\CIPolicies\%dl%d">nul 2>&1
if exist "%save%MySecurityDefaults.reg" %reg% import "%save%MySecurityDefaults.reg">nul 2>&1
call :RegDll
::keep SAC/HVCI/VulnerableDriverBlocklist disabled after backup import to avoid BSOD/boot issues if unsigned drivers/programs were installed, user must re-enable them manually
%ra% "HKLM\%scc%\CI\Policy" /v "VerifiedAndReputablePolicyState" %d0%>nul 2>&1
%ra% "HKLM\%hvci%" /v "%el%d" %d0%>nul 2>&1
%ra% "HKLM\%scc%\CI\Config" /v "VulnerableDriverBlocklist%el%" %d0%>nul 2>&1
%bcdedit% /deletevalue {current} vsmlaunchtype>nul 2>&1
set "ForRestore="
exit /b

:RegDll
%msg% "Register security libraries..." "Регистрация библиотек безопасности..."
%regsvr32% /s "%pfwd%\shellext.dll">nul 2>&1
%regsvr32% /s "%pfwd%\AMMonitoringProvider.dll">nul 2>&1
%regsvr32% /s "%pfwd%\%df%erCSP.dll">nul 2>&1
%regsvr32% /s "%pfwd%\MpOAV.dll">nul 2>&1
%regsvr32% /s "%pfwd%\MpProvider.dll">nul 2>&1
%regsvr32% /s "%pfwd%\MpUxAgent.dll">nul 2>&1
%regsvr32% /s "%pfwd%\MsMpCom.dll">nul 2>&1
%regsvr32% /s "%pfwd%\ProtectionManagement.dll">nul 2>&1
%regsvr32% /s "%pfwd% Advanced Threat Protection\Classification\cmicarabicwordbreaker.dll">nul 2>&1
%regsvr32% /s "%pfwd% Advanced Threat Protection\Classification\korwbrkr.dll">nul 2>&1
%regsvr32% /s "%pfwd% Advanced Threat Protection\Classification\mce.dll">nul 2>&1
%regsvr32% /s "%pfwd% Advanced Threat Protection\Classification\upe.dll">nul 2>&1
%regsvr32% /s "%sysdir%%ss%ps.dll">nul 2>&1
%regsvr32% /s "%sysdir%ieapfltr.dll">nul 2>&1
%regsvr32% /s "%sysdir%ThreatResponseEngine.dll">nul 2>&1
%regsvr32% /s "%sysdir%webthreatdefsvc.dll">nul 2>&1
if exist "%pdwd%" for /d %%D in ("%pdwd%\*") do (
	%regsvr32% /s "%%D\shellext.dll">nul 2>&1
	%regsvr32% /s "%%D\AMMonitoringProvider.dll">nul 2>&1
	%regsvr32% /s "%%D\%df%erCSP.dll">nul 2>&1
	%regsvr32% /s "%%D\MpOAV.dll">nul 2>&1
	%regsvr32% /s "%%D\MpProvider.dll">nul 2>&1
	%regsvr32% /s "%%D\MpUxAgent.dll">nul 2>&1
	%regsvr32% /s "%%D\MsMpCom.dll">nul 2>&1
	%regsvr32% /s "%%D\ProtectionManagement.dll">nul 2>&1
)
if exist "%ProgramData%\Microsoft\%wd% Advanced Threat Protection\Platform" for /d %%D in ("%ProgramData%\Microsoft\%wd% Advanced Threat Protection\Platform\*") do (
	%regsvr32% /s "%%D\cmicarabicwordbreaker.dll">nul 2>&1
	%regsvr32% /s "%%D\korwbrkr.dll">nul 2>&1
	%regsvr32% /s "%%D\mce.dll">nul 2>&1
	%regsvr32% /s "%%D\upe.dll">nul 2>&1
)
%regsvr32% /s "%sysdir%SecurityHealthAgent.dll">nul 2>&1
%regsvr32% /s "%sysdir%SecurityHealthProxyStub.dll">nul 2>&1
if exist "%sysdir%SecurityHealth" for /d %%D in ("%sysdir%SecurityHealth\*") do (
  %regsvr32% /s "%%D\SecurityHealthAgent.dll">nul 2>&1
  %regsvr32% /s "%%D\SecurityHealthProxyStub.dll">nul 2>&1
  %regsvr32% /s "%%D\SecurityHealthSSO.dll">nul 2>&1
)
%regsvr32% /s "%sysdir%SecurityCenterBrokerPS.dll">nul 2>&1
%regsvr32% /s "%sysdir%wscapi.dll">nul 2>&1
%regsvr32% /s "%sysdir%wscisvif.dll">nul 2>&1
if exist %regsvr% (
	%regsvr% /s "%syswow%\%ss%ps.dll">nul 2>&1
	%regsvr% /s "%syswow%\ieapfltr.dll">nul 2>&1
	%regsvr% /s "%syswow%\SecurityCenterBrokerPS.dll">nul 2>&1
	%regsvr% /s "%sys%:\Program Files (x86)\%wd%\MpOAV.dll">nul 2>&1
	%regsvr% /s "%sys%:\Program Files (x86)\%wd%\shellext.dll">nul 2>&1
	if exist "%pdwd%" for /d %%D in ("%pdwd%\*") do (
		%regsvr% /s "%%D\x86\MpOAV.dll">nul 2>&1
		%regsvr% /s "%%D\x86\shellext.dll">nul 2>&1
	)
)
exit /b

:UnBrokeService
setlocal EnableDelayedExpansion
%rq% "HKLM\%scs%\%~1" >nul 2>&1 && (
	set "DependOnServiceValue="
    for /f "tokens=2,*" %%a in ('%rq% "HKLM\%scs%\%~1" /v "DependOnServiceOriginal" 2^>nul') do set "DependOnServiceValue=%%b"
	%rd% "HKLM\%scs%\%~1" /v "DependOnServiceOriginal" /f>nul 2>&1
    (%rq% "HKLM\%scs%\%~1" /v "DependOnService" 2>nul|%find% "OFF">nul 2>&1)&&(%rd% "HKLM\%scs%\%~1" /v "DependOnService" /f>nul 2>&1)
	if not "!DependOnServiceValue!"=="" %ra% "HKLM\%scs%\%~1" /v "DependOnService" /t %msz% /d "!DependOnServiceValue!" /f >nul 2>&1
)
endlocal
exit /b

:ListUWP
set "UWP=%~1"
set UwpName=
for /f "tokens=*" %%a in ('%rq% "%uwpsearch%" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do (set "UwpName=%%~nxa"&call :AddListUWP)
exit /b

:AddListUWP
echo HKLM:\%appx%\Deprovisioned\%UwpName%>>"%hc%"
echo HKLM:\%appx%\EndOfLife\S-1-5-18\%UwpName%>>"%hc%"
for /f "tokens=*" %%a in ('%rq% "HKLM\%appx%" ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-"') do (
	echo HKLM:\%appx%\EndOfLife\%%~nxa\%UwpName%>>"%hc%"
	echo HKLM:\%appx%\Deleted\EndOfLife\%%~nxa\%UwpName%>>"%hc%"
	echo HKLM:\%appx%\%%~nxa\%UwpName%>>"%hc%")
exit /b

:BlockUWP
set "UWP=%~1"
set UwpName=
for /f "tokens=*" %%a in ('%rq% "%uwpsearch%" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do (set "UwpName=%%~nxa"&call :DoBlockUWP)
exit /b

:DoBlockUWP
%ra% "HKLM\%appx%\Deprovisioned\%UwpName%" /f>nul 2>&1
%ra% "HKLM\%appx%\EndOfLife\S-1-5-18\%UwpName%" /f>nul 2>&1
for /f "tokens=*" %%a in ('%rq% "HKLM\%appx%" ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-"') do (
	%ra% "HKLM\%appx%\EndOfLife\%%~nxa\%UwpName%" /f>nul 2>&1
	%ra% "HKLM\%appx%\Deleted\EndOfLife\%%~nxa\%UwpName%" /f>nul 2>&1
)
exit /b

:UnBlockUWP
set "UWP=%~1"
set "UwpSeen="
set "UwpFallback="
set "UwpDone=|"
for /f "tokens=*" %%a in ('%rq% "%uwpsearch%" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do (set "UwpName=%%~nxa"&call :CheckSeenUWP)
for /f "tokens=*" %%a in ('%rq% "HKLM\%appx%\InboxApplications" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do (set "UwpName=%%~nxa"&call :CheckSeenUWP)
for /f "tokens=*" %%a in ('%rq% "HKLM\%appx%\Deprovisioned" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do (set "UwpName=%%~nxa"&call :CheckSeenUWP)
for /f "tokens=*" %%a in ('%rq% "HKLM\%appx%\Deprovisioned" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do %rd% "%%a" /f >nul 2>&1
set "UwpSeen="
set "UwpFallback="
set "UwpDone="
exit /b

:CheckSeenUWP
echo. %UwpSeen% | %find% /i " %UwpName% ">nul 2>&1 && exit /b
set "UwpSeen=%UwpSeen% %UwpName%"

:DoUnBlockUWP
set "UwpPath="
for /f "tokens=2*" %%u in ('%rq% "%uwpsearch%\%UwpName%" /v "Path" 2^>nul') do set "UwpPath=%%v"
%ifNdef% UwpPath for /f "tokens=2*" %%u in ('%rq% "HKLM\%appx%\InboxApplications\%UwpName%" /v "Path" 2^>nul') do set "UwpPath=%%v"
%ifdef% UwpPath if /i not "%UwpPath:~-4%"==".xml" set "UwpPath=%UwpPath%\AppxManifest.xml"
%ifdef% UwpPath if not exist "%UwpPath%" set "UwpPath="
%ifNdef% UwpPath if exist "%windir%\SystemApps\%UwpName%\AppXManifest.xml" set "UwpPath=%windir%\SystemApps\%UwpName%\AppXManifest.xml"
%ifNdef% UwpPath if exist "%sys%:\Program Files\WindowsApps\%UwpName%\AppXManifest.xml" set "UwpPath=%sys%:\Program Files\WindowsApps\%UwpName%\AppXManifest.xml"
%ifNdef% UwpPath %ifNdef% UwpFallback (
	echo "%UwpName%"|%findstr% /i /c:"_split." /c:"_~_">nul 2>&1 || (
		for /d %%f in ("%windir%\SystemApps\*%UWP%*") do if not defined UwpPath if exist "%%f\AppXManifest.xml" set "UwpPath=%%f\AppXManifest.xml"
		%ifNdef% SAFEBOOT_OPTION if not defined UwpPath (
			chcp 437 >nul 2>&1
			for /f "usebackq delims=" %%f in (`%sysdir%WindowsPowerShell\v1.0\powershell.exe -MTA -NoP -NoL -NonI -EP Bypass -c "Get-AppxPackage -AllUsers '*%UWP%*' -EA 0 | Where-Object { -not $_.IsResourcePackage -and -not $_.IsBundle -and $_.InstallLocation } | Select-Object -ExpandProperty InstallLocation" 2^>nul`) do if not defined UwpPath if not "%%f"=="" if exist "%%f\AppXManifest.xml" set "UwpPath=%%f\AppXManifest.xml"
			chcp 65001 >nul 2>&1
		)
		if not defined UwpPath for /d %%f in ("%sys%:\Program Files\WindowsApps\*%UWP%*") do if exist "%%f\AppXManifest.xml" (
			echo "%%~nxf"|%findstr% /i /r /c:"_x64__" /c:"_x86__" /c:"_arm64__" /c:"_neutral__">nul 2>&1 && (if not defined UwpPath set "UwpPath=%%f\AppXManifest.xml")
		)
		if not defined UwpPath for /d %%f in ("%sys%:\Program Files\WindowsApps\*%UWP%*") do if not defined UwpPath if exist "%%f\AppXManifest.xml" set "UwpPath=%%f\AppXManifest.xml"
		set "UwpFallback=1"
	)
)
%rd% "HKLM\%appx%\Deprovisioned\%UwpName%" /f >nul 2>&1
%rd% "HKLM\%appx%\EndOfLife\S-1-5-18\%UwpName%" /f >nul 2>&1
for /f "tokens=*" %%u in ('%rq% "HKLM\%appx%" ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-"') do (
	%rd% "HKLM\%appx%\EndOfLife\%%~nxu\%UwpName%" /f >nul 2>&1
	%rd% "HKLM\%appx%\Deleted\EndOfLife\%%~nxu\%UwpName%" /f >nul 2>&1
)
%ifdef% UwpPath if exist "%UwpPath%" (
	echo "%UwpDone%"|%find% /i "|%UwpPath%|">nul 2>&1 || (
		set "UwpDone=%UwpDone%%UwpPath%|"
		chcp 437 >nul 2>&1
		%psc% -c "Add-AppxPackage -%dl%DevelopmentMode -Register '%UwpPath%'" >nul 2>&1
		chcp 65001 >nul 2>&1
	)
)
%ifNdef% SAFEBOOT_OPTION (
	chcp 437 >nul 2>&1
	%psc% -c "Reset-AppxPackage -Package %UwpName%" >nul 2>&1
	chcp 65001 >nul 2>&1
)
exit /b

:WinRE
set winre=
%reagentc% /boottore>nul 2>&1 && set winre=1
%ifNdef% winre (%reagentc% /enable>nul 2>&1 && (%reagentc% /boottore>nul 2>&1 && set winre=1))
%ifNdef% winre (
	%ifNdef% SAFEBOOT_OPTION (
		%msg% "Windows Recovery Environment is missing or cannot be enabled" "В системе отсутствует Среда восстановления Windows или её невозможно включить"
	) else (
		%msg% "You cannot reboot into WinRE from Safe Mode" "Нельзя перезагрузиться в WinRE из безопасного режима"
	)
	%ifNdef% arg1 (echo.&pause&exit /b 1) else (exit)
)
%manage-bde% -protectors %sys%: -%dl% -rebootcount 1 >nul 2>&1
%msg% "The computer will now reboot into Windows Recovery Environment" "Компьютер сейчас перезагрузится в Среду восстановления Windows"
%ifNdef% arg1 (%shutdown% /r /f /t 3 /c "Reboot WinRE") else (%shutdown% /r /f /t 1 /c "Reboot WinRE")
%timeout% /t 4
exit /b 0

:SAC
reg load HKLM\sac %sys%:\windows\system32\config\system
set "cs=controlset001"
for /f "tokens=3" %%a in ('%rq% HKLM\sac\Select /v Current 2^>nul') do set /a "csn=%%a" 2>nul&&call set "cs=000%%csn%%"
if not "%cs%"=="controlset001" set "cs=controlset%cs:~-3%"
reg add HKLM\sac\%cs%\control\ci\policy /v VerifiedAndReputablePolicyState /t REG_DWORD /d 2 /f 
reg add HKLM\sac\%cs%\control\ci\protected /v VerifiedAndReputablePolicyStateMinValueSeen /t REG_DWORD /d 2 /f
reg unload HKLM\sac
reg load HKLM\sac2 %sys%:\windows\system32\config\SOFTWARE
reg add "HKLM\sac2\Microsoft\%wd%" /v SacLearningModeSwitch /t REG_DWORD /d 0 /f
reg unload HKLM\sac2
goto :EOF

:MiniHelp
cls
echo.
%msg% " [32;4mGroup Policies                                                                    [0m" " [32;4mГрупповые политики                                                                [0m"
echo.
%msg% " Legally. Documented. Incomplete." " Легально. Документированно. Неполноценно."
%msg% " Only known group policies are applied through the registry and .pol files." " Применяются только известные групповые политики через реестр и файлы .pol."
%msg% " Drivers, services, and background processes are active," " Драйверы, службы и фоновые процессы активны,"
%msg% " but do not perform any actions." " но не выполняют никаких действий."
echo.
%msg% " [1;33;4mPolicies + Registry Settings                                                      [0m" " [1;33;4mПолитики + Настройки реестра                                                      [0m"
echo.
%msg% " Semi-legally. Almost complete." " Полулегально. Почти полноценно."
%msg% " In addition to policies, known tweaks are applied to %dl%" " В дополнение к политикам применяются известные твики отключающие"
%msg% " various protection aspects." " различные аспекты защит."
%msg% " Only drivers and services are active in the background, performing no actions" " Только драйверы и службы активны в фоне, не выполняют никаких действий"
echo.
%msg% " [33;4mPolicies + Settings + Disabling Services and drivers                              [0m" " [33;4mПолитики + Настройки + Отключение служб и драйверов                               [0m"
echo.
%msg% " Illegally. Complete." " Нелегально. Полноценно."
%msg% " Also %dl%s the startup of all related services and drivers." " Также отключается запуск всех сопутствующих служб и драйверов."
%msg% " No background activities" " Никаких фоновых активностей"
echo.
%ifdef% ViewBlock %msg% " [1;31;4mPolicies + Settings + Disabling Services and drivers + Block launch               [0m" " [1;31;4mПолитики + Настройки + Отключение служб и драйверов + Блокировка запуска          [0m"
%ifdef% ViewBlock echo.
%ifdef% ViewBlock %msg% " Hacker-style. Excessive." " По-хакерски. Избыточно."
%ifdef% ViewBlock %msg% " Blocks the launch of known protection processes by assigning an incorrect debugger" " Блокируется запуск известных процессов защит с помощью назначения неправильного"
%ifdef% ViewBlock %msg% " in the registry and blocking the startup of services using a broken dependency." " дебагера в реестре и блокировка запуска служб с помощью сломанной зависимости."
%ifdef% ViewBlock %msg% " Helps reduce the risk of enabling the %df%er during a Windows update." " Помогает снизить риск включения защитника при обновлении Windows."
%ifdef% ViewBlock %msg% " However, it may cause freezes if the defender is enabled during updates." " Но может привести к зависаниям в случае включения защитника при обновлении."
%msg% " [4;1;30mPress any key to return...                                                        [0m" " [4;1;30mНажмите любую клавишу для возврата...                                             [0m"
pause>nul 2>&1
exit /b

:Status
cls
set "MpStatus="&set "DefOn="&set "DefReal="&set "DefTamper="&set "DefSmart="&set "DefVBS="&set "DefVBSreg="&set "DefVBSps="&set "DefHVCIps="&set "DefVBSLock="&set "hyperv="&set "hypervbcd="&set "hypervfeat="&set "hypervrun="&set "DefLsa="&set "DefLsaLock="&set "DefCred="&set "DefCredps="&set "DefCredLock="&set "bitlocker="&set "ASRRules="
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
set ON=[31mON[0m
set OFF=[1;32mOFF[0m
set DEL=[1;35mDEL[0m
set OFFRUN=[32mOFF[0m  [1;35mRUNNING[0m
set ONLOCK=[31mON[0m  [1;35mLOCKED[0m
set "defend=[4;36mMicrosoft %df%er                                                                      [0m "
set "ssn=[4;36mSmartscreen                                                                             [0m "
set "secb= [SecureBoot "
set "bitl= [BitLocker "
set "hyp= [Hypervisor "
%ifNdef% Lang (
	set "av= Third-party Antivirus: "
	set "noav= Third-party antivirus is not installed or registered in the security center"
	set "avfilt= Antivirus is installed but not registered in the security center. "
	set "realtime= %rtp%                                                                    "
	set "tamper= Tamper protection                                                                       "
	set "smart= Smart App Control                                                                       "
	set "vbs= Virtual based security                                                                  "
	set "lsa= Local Security Authority protection                                                     "
	set "cred= Credential Guard                                                                        "
	set "asrr= Attack surface reduction ASR rules [%el%d]                                           "
	set "sht= Scheduled tasks                    [%el%d^|Total]                                     "
    set "evts= Event logs                         [%el%d^|Total]                                     "
	set "conm= Context menu                                                                            "
	set "serv= [4;1mServices[4;1;30m                                                                               [0m"
	set  "drv= [4;1mDrivers[4;1;30m                                                                                [0m"
	set "ssp= Smartscreen parameters [%el%d^|Total]                                                 "
	set "ssd=Warning for downloaded files              "
	set "wsec=[4;36mWindows Security                                                                        [0m "
    set "uwpsec=UWP App                                  "
   	set "hid=Visible in settings                       "
	set "noti=Notifications                            "
	set "tray=Tray icon                                 "
	set "aplk= AppLocker drivers and services                                                         "
	set "cippol= Code integrity [App Control] policies [Active]                                    "
) else (
	set "av= Сторонний антивирус: "
	set "noav= Сторонний антивирус не установлен или не зарегистрирован в центре безопасности"
	set "avfilt= Антивирус установлен но не зарегистрирован в центре безопасности. "
	set "realtime= Защита в реальном времени                                                               "
	set "tamper= Защита от подделки                                                                      "
	set "smart= Интеллектуальное управление приложениями                                                "
	set "vbs= Безопасность на основе виртуализации                                                    "
	set "lsa= Защита локальной системы безопасности                                                   "
	set "cred= Credential Guard                                                                        "
	set "asrr= Правила сокращения направлений атак ASR [Включено]                                     "
	set "sht= Задачи в планировщике                   [Включено^|Всего]                               "
    set "evts= Журналы событий                         [Включено^|Всего]                               "
	set "conm= Контекстное меню                                                                        "
	set "serv= [4;1mСлужбы[4;1;30m                                                                                 [0m"
	set  "drv= [4;1mДрайверы[4;1;30m                                                                               [0m"
	set "ssp= Параметры Smartscreen [Включено^|Всего]                                                 "
	set "ssd=Оповещение для скачанных файлов           "
	set "wsec=[4;36mБезопасность Windows                                                                    [0m "
    set "uwpsec=UWP приложение                           "
	set "hid=Видно в настройках                        "
	set "noti=Уведомления                              "
	set "tray=Значок в трее                             "
	set "aplk= AppLocker драйверы и службы                                                            "
	set "cippol= Политики целостности кода [Управления приложениями] [Активные]                     "
)
%ifdef% WindowsVersion goto :SkipWinVer
%msg% "Determining the Windows version..." "Определение версии Windows..."
for /f "tokens=4 delims= " %%v in ('ver') do set "win=%%v"
for /f "tokens=3 delims=." %%v in ('echo  %win%') do set /a "build=%%v"
for /f "tokens=1 delims=." %%v in ('echo  %win%') do set /a "win=%%v"
for /f "tokens=4" %%a in ('ver') do set "WindowsBuild=%%a"
set "WindowsBuild=%WindowsBuild:~5,-1%"
for /f "tokens=2*" %%a in ('%rq% "HKLM\%smw% NT\%cv%" /v ProductName') do set "WindowsVersion=%%b"
for /f %%A in ("%build%") do if %%A geq 22000 set WindowsVersion=%WindowsVersion:10=11%
:SkipWinVer
%msg% " [1;36m%WindowsVersion% %WindowsBuild%[0m [34m[script %asv%][0m [4;1;30mSystem analysis...[0m" " [1;36m%WindowsVersion% %WindowsBuild%[0m [34m[script %asv%][0m [4;1;30mАнализ системы...[0m"
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
set "ActiveAV="
chcp 437 >nul 2>&1
for /f "usebackq tokens=*" %%G IN (`%sysdir%WindowsPowerShell\v1.0\powershell.exe -MTA -NoP -NoL -NonI -EP Bypass -c "Get-CimInstance -ClassName AntiVirusProduct -Namespace root/SecurityCenter2 -EA 0 | Where-Object { ($_.productState -eq 397312 -or $_.productState -eq 266240) -and $_.displayName -ne 'Windows Defender' } | Select-Object -ExpandProperty displayName -First 1"`) do (set "ActiveAV=%%G")
chcp 65001 >nul 2>&1
call :CheckAV
%ifdef% ActiveAV (echo %av%[36m%ActiveAV%[0m) else (%ifdef% FiltersAV (echo %avfilt%%FiltersAV%) else (echo %noav%))
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
chcp 437 >nul 2>&1
%psc% -c "Write-host SecureBoot $(Confirm-SecureBootUEFI);Write-Host Bitlocker $((Get-BitLockerVolume -MountPoint %sys%:).VolumeStatus);Write-Host HypervisorPresent $((Get-CimInstance -ClassName Win32_ComputerSystem).HypervisorPresent);Get-MpComputerStatus;$dg=Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard;if($dg){Write-Host VBSStatus $dg.VirtualizationBasedSecurityStatus;Write-Host VBSServices (','+($dg.SecurityServicesRunning -join ',')+ ',')};$tns=@('\Microsoft\Windows\%wd%\%wd% Cache Maintenance','\Microsoft\Windows\%wd%\%wd% Cleanup','\Microsoft\Windows\%wd%\%wd% Scheduled Scan','\Microsoft\Windows\%wd%\%wd% Verification','\Microsoft\Windows\%wd%\%wd% Update','\Microsoft\Windows\AppID\%ss%Specific','\Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh','\Microsoft\Windows\Windows Error Reporting\QueueReporting');if($env:DisableAppLocker){$tns+=@('\Microsoft\Windows\AppID\PolicyConverter','\Microsoft\Windows\AppID\VerifiedPublisherCertStoreCheck')};$tc=0;$td=0;foreach($tn in $tns){$i=$tn.LastIndexOf('\')+1;$t=Get-ScheduledTask -TaskPath $tn.Substring(0,$i) -TaskName $tn.Substring($i) -EA 0;if($t){$tc++;if($t.State -eq 'Disabled'){$td++}}};Write-Host TasksCount $tc;Write-Host TasksDisabled $td">"%temp%\%AS%status.txt" 2>&1
chcp 65001 >nul 2>&1
call :CheckGuardStatus
%find% "SecureBoot True" "%temp%\%AS%status.txt">nul 2>&1&&set secboot=1||set secboot=
%find% "Bitlocker FullyEncrypted" "%temp%\%AS%status.txt">nul 2>&1&&set bitlocker=1
%find% "Bitlocker EncryptionInProgress" "%temp%\%AS%status.txt">nul 2>&1&&set bitlocker=1
%ifdef% Lang (set "info= [Службы-Драйверы: [31mЗапущено [33mВключено [1;32mВыключено[0m]") else (set "info= [Services-Drivers: [31mRunning [33m%el%d [1;32m%dl%d[0m]")
%ifdef% hypervbcd (%ifdef% hypervrun (set "hvmsg=%hyp%[31mON[0m [31mActive[0m]") else (set "hvmsg=%hyp%[31mON[0m [1;30mInactive[0m]")) else (%ifdef% hypervrun (set "hvmsg=%hyp%[1;32mOFF[0m [1;35mActive[0m]") else (%ifdef% hypervfeat (set "hvmsg=%hyp%[1;32mOFF[0m [1;35mHyperV[0m]") else (set "hvmsg=%hyp%[1;32mOFF[0m]")))
%ifdef% secboot (set "secmsg=%secb%[36mON[0m]") else (set "secmsg=%secb%[36mOFF[0m]")
%ifdef% bitlocker (set "secmsg=%secmsg%%bitl%%ON%]%hvmsg%") else (set "secmsg=%secmsg%%bitl%%OFF%]%hvmsg%")
echo %secmsg%
echo %info%
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
del /f /q "%temp%\%AS%WTDS.txt">nul 2>&1
if exist "%pfwd%\MsMpEng.exe" (set DefExist=1) else (set "DefExist=")
call :isProcess "MsMpEng.exe"&&set DefRun=1||set DefRun=
set "DefMode="
%find% "Antivirus%el%d" "%temp%\%AS%status.txt">nul 2>&1||goto :SkipPSCheck
%findstr% /r /c:"Antivirus%el%d *: *True" "%temp%\%AS%status.txt" >nul 2>&1&&set DefOn=1||set DefOn=
%findstr% /r /c:"RealTimeProtection%el%d *: *True" "%temp%\%AS%status.txt" >nul 2>&1&& set DefReal=1 || set DefReal=
%findstr% /r /c:"IsTamperProtected *: *True" "%temp%\%AS%status.txt" >nul 2>&1&&set DefTamper=1||set DefTamper=
%findstr% /r /c:"SmartAppControlState *: *On" "%temp%\%AS%status.txt" >nul 2>&1&&set DefSmart=1||set DefSmart=
%ifNdef% DefSmart %findstr% /r /c:"SmartAppControlState *: *Eval" "%temp%\%AS%status.txt" >nul 2>&1&&set DefSmart=1||set DefSmart=
for /f "tokens=1* delims=:" %%A in ('%findstr% /b /c:"AMRunningMode" "%temp%\%AS%status.txt" 2^>nul') do for /f "tokens=*" %%C in ("%%B") do set "DefMode=%%C"
set MpStatus=1
:SkipPSCheck
%ifdef% MpStatus goto :SkipRegCheck
(%rq% "HKLM\%smwd%">nul 2>&1)&&((%rq% "HKLM\%smwd%" /v "%dl%AntiVirus" 2>nul|%find% "0x1">nul 2>&1)&&set "DefOn="||set DefOn=1)
(%rq% "HKLM\%smwd%">nul 2>&1)&&((%rq% "HKLM\%smwd%" /v "%dl%AntiSpyware" 2>nul|%find% "0x1">nul 2>&1)&&set "DefOn=")
(%rq% "HKLM\%spmwd%" /v "%dl%AntiVirus" 2>nul|%find% "0x1">nul 2>&1)&&set "DefOn="
(%rq% "HKLM\%spmwd%" /v "%dl%AntiSpyware" 2>nul|%find% "0x1">nul 2>&1)&&set "DefOn="
(%rq% "HKLM\%smwd%">nul 2>&1)&&((%rq% "HKLM\%smwd%\%rtp%" /v "%dl%RealtimeMonitoring" 2>nul|%find% "0x1">nul 2>&1)&&set "DefReal="||set DefReal=1)||set "DefOn="
(%rq% "HKLM\%spmwd%\%rtp%" /v "%dl%RealtimeMonitoring" 2>nul|%find% "0x1">nul 2>&1)&&set "DefReal="
(%rq% "HKLM\%smwd%\Features" /v "TamperProtection">nul 2>&1)&&((%rq% "HKLM\%smwd%\Features" /v "TamperProtection" 2>nul|%find% "0x4">nul 2>&1)&&set "DefTamper="||set DefTamper=1)||set "DefTamper="
(%rq% "HKLM\%smwd%" /v "VerifiedAndReputableTrustMode%el%d">nul 2>&1)&&((%rq% "HKLM\%smwd%" /v "VerifiedAndReputableTrustMode%el%d" 2>nul|%find% "0x0">nul 2>&1)&&set "DefSmart="||set DefSmart=1)||set "DefSmart="
(%rq% "HKLM\%scc%\CI\Policy" /v "VerifiedAndReputablePolicyState" 2>nul|%find% "0x0">nul 2>&1)&&set "DefSmart="
:SkipRegCheck
%ifdef% DefExist  (%ifdef% DefRun (%ifdef% DefOn (echo %defend%%ON%) else (echo %defend%%OFFRUN%)) else (echo %defend%%OFF%)) else (echo %defend%%DEL%)
%ifdef% DefReal   (echo %realtime%%ON%) else (echo %realtime%%OFF%)
%ifdef% DefTamper (echo %tamper%%ON%) else (echo %tamper%%OFF%)
%ifdef% DefSmart  (echo %smart%%ON%) else (echo %smart%%OFF%)
chcp 65001 >nul 2>&1
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
set /a TasksCount=0
set /a TasksDisabled=0
for /f "tokens=2" %%a in ('%findstr% /b /c:"TasksCount " "%temp%\%AS%status.txt" 2^>nul') do set /a TasksCount=%%a
for /f "tokens=2" %%a in ('%findstr% /b /c:"TasksDisabled " "%temp%\%AS%status.txt" 2^>nul') do set /a TasksDisabled=%%a
del /f /q "%temp%\%AS%status.txt">nul 2>&1
%ifdef% DefVBS (%ifdef% DefVBSLock (echo %vbs%%ONLOCK%) else (%ifNdef% DefVBSreg (%ifdef% hyperv (echo %vbs%[36mON[0m  [1;35mHyperV[0m) else (echo %vbs%%ON%)) else (echo %vbs%%ON%))) else (echo %vbs%%OFF%)
%ifdef% DefLsaLock (echo %lsa%%ONLOCK%) else (%ifdef% DefLsa (echo %lsa%%ON%) else (echo %lsa%%OFF%))
%ifdef% DefCredLock (echo %cred%%ONLOCK%) else (%ifdef% DefCred (echo %cred%%ON%) else (echo %cred%%OFF%))
set /a ASRCount=0
for /f "tokens=1" %%i in ('%rq% "HKLM\%wdeg%\ASR\Rules" 2^>nul ^| %find% "0x1"') do set /a ASRCount+=1
if %ASRCount%==0 for /f "tokens=2*" %%a in ('%rq% "HKLM\%spmp%" /v ASRRules 2^>nul ^| %find% "ASRRules"') do set "ASRRules=%%b"
if %ASRCount% gtr 0 goto :DoneASR
:LoopASR
%ifNdef% ASRRules goto :DoneASR
for /f "tokens=1* delims=|" %%a in ("%ASRRules%") do (
    call :CheckASR "%%a"
    set "ASRRules=%%b"
)
goto :LoopASR
:DoneASR
if %ASRCount% gtr 0 (echo %asrr%[[31m%ASRCount%[0m]) else (echo %asrr%[[1;32m0[0m])  
call :process_services "MDCoreSvc Sense webthreatdefsvc webthreatdefusersvc WinDefend"
set "colored_services_list="
set /p "colored_services_list=" < "%temp%\%AS%service_list.tmp"
del /f /q "%temp%\%AS%service_list.tmp">nul 2>&1
set "summary_services=[%serv_count_running%^|%serv_count_enabled%^|%serv_count_disabled%^|%serv_count_total%]"
echo %serv%%summary_services%
%ifdef% colored_services_list echo  %colored_services_list%
call :process_services "MsSecFlt MsSecWfp WdNisDrv WdAiNisDrv WdNisSvc wtd WdBoot WdDevFlt WdFilter MsSecCore wesp wespelam KslD"
set "colored_drivers_list="
set /p "colored_drivers_list=" < "%temp%\%AS%service_list.tmp"
del /f /q "%temp%\%AS%service_list.tmp">nul 2>&1
set "summary_drivers=[%serv_count_running%^|%serv_count_enabled%^|%serv_count_disabled%^|%serv_count_total%]"
echo %drv%%summary_drivers%
%ifdef% colored_drivers_list echo  %colored_drivers_list%
set /a Task%el%d=%TasksCount%-%TasksDisabled%
if "%TaskEnabled%"=="0" (echo %sht%[[1;32m%TaskEnabled%[0m^|%TasksCount%]) else (echo %sht%[[31m%TaskEnabled%[0m^|%TasksCount%])
call :EventsCount
if "%eventenabled%"=="0"  (echo %evts%[[1;32m%eventenabled%[0m^|%eventscount%]) else (echo %evts%[[31m%eventenabled%[0m^|%eventscount%])
set ContextCount=0
%rq% "HKLM\%scl%\CLSID\{09A47860-11B0-4DA5-AFA5-26D86198A780}">nul 2>&1&&(%rq% "HKLM\%smw%\%cv%\Shell Extensions\Blocked" /v "{09A47860-11B0-4DA5-AFA5-26D86198A780}">nul 2>&1||set ContextCount=1)
if not "%ContextCount%"=="0" (echo %conm%%ON%) else (echo %conm%%OFF%)
if exist "%sysdir%%ss%.exe" (set SsExist=1) else (set "SsExist=")
call :isProcess "%ss%.exe"&&set SsRun=1||set SsRun=
%rq% "HKLM\%scl%\CLSID\{a463fcb9-6b1c-4e0d-a80b-a2ca7999e25d}\LocalServer32">nul 2>&1&&set SsOn=1||set SsOn=
%ifdef% SsExist (%ifdef% SsRun (%ifdef% SsOn (echo %ssn%%ON%) else (echo %ssn%%OFFRUN%)) else (echo %ssn%%OFF%)) else (echo %ssn%%DEL%)
set /a SSCount=0
%ifNdef% DefSmart (%rq% "HKLM\%spm%\Windows\System" /v "%el%%ss%" 2>nul|%find% "0x0">nul 2>&1||(%rq% "HKLM\%smw%\%cv%\Explorer" /v "%ss%%el%d" 2>nul|%find% "Off">nul 2>&1||set /a SSCount+=1)) else set /a SSCount+=1
(%rq% "HKLM\%spm%\Edge" /v "%ss%%el%d" 2>nul|%find% "0x0">nul 2>&1)||((%rq% "HKCU\%spm%\Edge" /v "%ss%%el%d" 2>nul|%find% "0x0">nul 2>&1)||(%rq% "HKCU\Software\Microsoft\Edge\%ss%%el%d" 2>nul|%find% "0x0">nul 2>&1||set /a SSCount+=1))
%ifdef% DefSmart (set /a SSCount+=1&goto :SkipWTDS)
%rq% "HKLM\%wtds%">nul 2>&1||goto :SkipWTDS
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
del /f /q "%temp%\%AS%WTDS.txt">nul 2>&1
set runasti="%sys%:\windows\regedit.exe" /e "%temp%\%AS%WTDS.txt" "HKEY_LOCAL_MACHINE\%wtds%"
call :TrustedRun || goto :CheckWTDSPolicy
set /a CheckFileCount=0
:CheckFileLoop
if exist "%temp%\%AS%WTDS.txt" for %%A in ("%temp%\%AS%WTDS.txt") do if %%~zA gtr 0 (
	>nul 2>&1 (ren "%temp%\%AS%WTDS.txt" "%AS%WTDS.tmp" && ren "%temp%\%AS%WTDS.tmp" "%AS%WTDS.txt") && goto :FileFound
)
set /a CheckFileCount+=1
if %CheckFileCount% geq 5 goto :CheckWTDSPolicy
%timeout% /t 1 /nobreak >nul 2>&1
goto :CheckFileLoop
:FileFound
type "%temp%\%AS%WTDS.txt" 2>nul|%find% """Service%el%d""=dword:00000000">nul 2>&1&&goto :EndCheckFile
:CheckWTDSPolicy
%rq% "HKLM\%spm%\Windows\WTDS\Components" /v "Service%el%d" 2>nul|%find% "0x0">nul 2>&1||set /a SSCount+=1
:EndCheckFile
del /f /q "%temp%\%AS%WTDS.txt">nul 2>&1
:SkipWTDS
(%rq% "HKLM\%spmwd%" /v "PUAProtection" 2>nul|%find% "0x0">nul 2>&1)||(%rq% "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\%wd%" /v "PUAProtection" 2>nul|%find% "0x0">nul 2>&1||set /a SSCount+=1)
(%rq% "HKCU\%ah%" /v "%el%WebContentEvaluation" 2>nul|%find% "0x0">nul 2>&1)||(%rq% "HKLM\%ah%" /v "%el%WebContentEvaluation" 2>nul|%find% "0x0">nul 2>&1||set /a SSCount+=1)
if %SSCount% gtr 0 (echo %ssp%[[31m%SSCount%[0m^|5]) else (echo %ssp%[[1;32m0[0m^|5])
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
chcp 437 >nul 2>&1
%psc% -c "Get-AppXPackage -AllUsers *ChxApp*"|%find% "ChxApp" >nul 2>&1&&set ssUWP=1||set ssUWP=
chcp 65001 >nul 2>&1
%ifdef% ssUWP call :CheckUWPState ChxApp ssUWP
%ifdef% ssUWP (echo  %uwpsec% %ON%) else (echo  %uwpsec%%OFF%)
set SaveZone=1
(%rq% "HKCU\%att%" /v "SaveZoneInformation" 2>nul|%find% "0x1">nul 2>&1)&&set "SaveZone="
%ifdef% SaveZone for /f "tokens=*" %%a in ('%rq% "HKU" 2^>nul ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-" ^| %findstr% /V "_Classes"') do ((%rq% "%%a\%att%" /v "SaveZoneInformation" 2>nul|%find% "0x1">nul 2>&1)&&set "SaveZone=")
%ifdef% SaveZone (echo  %ssd% %ON%) else (echo  %ssd%%OFF%)   
%sc% query SecurityHealthService|%find% "RUNNING">nul 2>&1&&set "wsecon=1"||set "wsecon="
%ifdef% wsecon (echo %wsec%%ON%) else (echo %wsec%%OFF%)
call :process_services "SecurityHealthService wscsvc SgrmAgent SgrmBroker"
set "colored_wsec_list="
set /p "colored_wsec_list=" < "%temp%\%AS%service_list.tmp"
del /f /q "%temp%\%AS%service_list.tmp">nul 2>&1
set "summary_wsec=[%serv_count_running%^|%serv_count_enabled%^|%serv_count_disabled%^|%serv_count_total%]"
echo %serv%%summary_wsec%
%ifdef% colored_wsec_list echo  %colored_wsec_list%
%msg% "[1;32mSystem analysis...[0m" "[1;32mАнализ системы...[0m"
chcp 437 >nul 2>&1
%psc% -c "Get-AppXPackage -AllUsers *SecHealth*"|%find% "SecHealth" >nul 2>&1&&set wsecUWP=1||set wsecUWP=
chcp 65001 >nul 2>&1
%ifdef% wsecUWP call :CheckUWPState sechealth wsecUWP
%ifdef% wsecUWP (echo  %uwpsec%%ON%) else (echo  %uwpsec%%OFF%)
(%rq% "HKLM\%spmwd%\UX Configuration" /v "UILockdown" 2>nul|%find% "0x1">nul 2>&1)&&set "wsecui="||set "wsecui=1"
set "_spv="
for /f "tokens=2*" %%a in ('%rq% "HKLM\%smw%\%cv%\Policies\Explorer" /v "SettingsPageVisibility" 2^>nul') do set "_spv=%%b"
%ifdef% _spv (
	echo "%_spv%"|%find% /i "showonly:">nul 2>&1 && (
		echo "%_spv%"|%find% /i "windows%df%er">nul 2>&1 || set "wsecui="
	)
	echo "%_spv%"|%find% /i "showonly:">nul 2>&1 || (
		echo "%_spv%"|%find% /i "windows%df%er">nul 2>&1 && set "wsecui="
	)
)
set "_spv="
%rq% "HKLM\%smw%\%cv%\Run" /v "SecurityHealth">nul 2>&1&&set "wsectray=1"||set "wsectray="
call :isProcess "SecurityHealthSystray.exe"&&set "wsectray=1"
(%rq% "HKLM\%wsc%\Systray" /v "HideSystray" 2>nul|%find% "0x1">nul 2>&1)&&set "wsectray="
(%rq% "HKCU\%ntf%" /v "%el%d" 2>nul|%find% "0x0">nul 2>&1)&&set "wsecnoti="||set "wsecnoti=1"
(%rq% "HKLM\%wsc%\Notifications" /v "%dl%Notifications" 2>nul|%find% "0x1">nul 2>&1)&&set "wsecnoti="
%ifdef% wsecui (echo  %hid%%ON%) else (echo  %hid%%OFF%)
%ifdef% wsectray (echo  %tray%%ON%) else (echo  %tray%%OFF%)
%ifdef% wsecnoti (echo  %noti%%ON%) else (echo  %noti%%OFF%)
%ifdef% DisableAppLocker call :process_services "AppID AppIDSvc applockerfltr"
%ifdef% DisableAppLocker del /f /q "%temp%\%AS%service_list.tmp">nul 2>&1
%ifdef% DisableAppLocker set "summary_aplk=[%serv_count_running%^|%serv_count_enabled%^|%serv_count_disabled%^|%serv_count_total%]"
%ifdef% DisableAppLocker echo %aplk%%summary_aplk%
set "CheckCIP="
%ifdef% DisableCIPolicies set CheckCIP=1
if exist "%sysdir%CodeIntegrity\CIPolicies\%dl%d" set CheckCIP=1
%ifdef% CheckCIP call :CIPoliciesCount
%ifdef% CheckCIP echo %cippol%cip:[%cip%] [1;30mp7b:[%psb%][0m
%ifdef% SAFEBOOT_OPTION del /f /q "%sys%:\%AS%.log">nul 2>&1
cls
%msg% " [1;36m%WindowsVersion% %WindowsBuild%[0m [34m[script %asv%][0m [4;1;30many key to return[0m" " [1;36m%WindowsVersion% %WindowsBuild%[0m [34m[script %asv%][0m [4;1;30mлюбая клавиша назад[0m"
%ifdef% ActiveAV (echo %av%[36m%ActiveAV%[0m) else (%ifdef% FiltersAV (echo %avfilt%%FiltersAV%) else (echo %noav%))
echo %secmsg%%info%
%ifdef% DefMode (set "DefModeStr= [1;30m%DefMode%[0m") else (set "DefModeStr=")
%ifdef% DefExist  (%ifdef% DefRun (%ifdef% DefOn (echo %defend%%ON%%DefModeStr%) else (echo %defend%%OFFRUN%)) else (echo %defend%%OFF%)) else (echo %defend%%DEL%)
%ifdef% DefOn (%ifdef% DefReal   (echo %realtime%%ON%) else (echo %realtime%%OFF%)) else (%ifdef% DefReal   (echo [1;30m%realtime%ON[0m) else (echo [1;30m%realtime%OFF[0m))
%ifdef% DefOn (%ifdef% DefTamper (echo %tamper%%ON%) else (echo %tamper%%OFF%)) else (%ifdef% DefTamper (echo [1;30m%tamper%ON[0m) else (echo [1;30m%tamper%OFF[0m))
%ifdef% DefSmart  (echo %smart%%ON%) else (echo %smart%%OFF%)
%ifdef% DefVBS (%ifdef% DefVBSLock (echo %vbs%%ONLOCK%) else (%ifNdef% DefVBSreg (%ifdef% hyperv (echo %vbs%[36mON[0m  [1;35mHyperV[0m) else (echo %vbs%%ON%)) else (echo %vbs%%ON%))) else (echo %vbs%%OFF%)
%ifdef% DefLsaLock (echo %lsa%%ONLOCK%) else (%ifdef% DefLsa (echo %lsa%%ON%) else (echo %lsa%%OFF%))
%ifdef% DefCredLock (echo %cred%%ONLOCK%) else (%ifdef% DefCred (echo %cred%%ON%) else (echo %cred%%OFF%))
%ifdef% DefReal   (if %ASRCount% gtr 0 (echo %asrr%[[31m%ASRCount%[0m]) else (echo %asrr%[[1;32m0[0m])) else (echo [1;30m%asrr%[%ASRCount%][0m) 
if "%eventenabled%"=="0"  (echo %evts%[[1;32m%eventenabled%[0m^|%eventscount%]) else (echo %evts%[[31m%eventenabled%[0m^|%eventscount%])
%ifdef% DefExist (if "%TaskEnabled%"=="0" (echo %sht%[[1;32m%TaskEnabled%[0m^|%TasksCount%]) else (echo %sht%[[31m%TaskEnabled%[0m^|%TasksCount%])) else (echo [1;30m%sht%[%TaskEnabled%^|%TasksCount%][0m)
if not "%ContextCount%"=="0" (echo %conm%%ON%) else (echo %conm%%OFF%)
echo %serv%%summary_services%
%ifdef% colored_services_list echo  %colored_services_list%
echo %drv%%summary_drivers%
%ifdef% colored_drivers_list echo  %colored_drivers_list%
%ifdef% SsExist (%ifdef% SsRun (%ifdef% SsOn (echo %ssn%%ON%) else (echo %ssn%%OFFRUN%)) else (echo %ssn%%OFF%)) else (echo %ssn%%DEL%)
%ifNdef% SsExist set "SsOn="
%ifdef% SsOn (if %SSCount% gtr 0 (echo %ssp%[[31m%SSCount%[0m^|5]) else (echo %ssp%[[1;32m0[0m^|5])) else (echo [1;30m%ssp%[%SSCount%^|5][0m)
%ifdef% ssUWP %ifdef% SaveZone echo [%uwpsec%%ON% ][%ssd%%ON% ]
%ifdef% ssUWP %ifNdef% SaveZone echo [%uwpsec%%ON% ][%ssd%%OFF%]
%ifNdef% ssUWP %ifdef% SaveZone echo [%uwpsec%%OFF%][%ssd%%ON% ]
%ifNdef% ssUWP %ifNdef% SaveZone echo [%uwpsec%%OFF%][%ssd%%OFF%]
%ifdef% wsecon (echo %wsec%%ON%) else (echo %wsec%%OFF%)
echo %serv%%summary_wsec%
%ifdef% colored_wsec_list echo  %colored_wsec_list%
%ifdef% wsecUWP %ifdef% wsecui echo [%uwpsec%%ON% ][%hid%%ON% ]
%ifdef% wsecUWP %ifNdef% wsecui echo [%uwpsec%%ON% ][%hid%%OFF%]
%ifNdef% wsecUWP %ifdef% wsecui echo [%uwpsec%%OFF%][%hid%%ON% ]
%ifNdef% wsecUWP %ifNdef% wsecui echo [%uwpsec%%OFF%][%hid%%OFF%]
set traynoti=
%ifdef% wsecon (%ifdef% wsecnoti (set "traynoti=[%noti%%ON% ]") else (set "traynoti=[%noti%%OFF%]")) else (%ifdef% wsecnoti (set "traynoti=[[1;30m%noti%ON[0m ]") else (set "traynoti=[[1;30m%noti%OFF[0m]"))  
%ifdef% wsecon (%ifdef% wsectray (set "traynoti=%traynoti%[%tray%%ON% ]") else (set "traynoti=%traynoti%[%tray%%OFF%]")) else (%ifdef% wsectray (set "traynoti=%traynoti%[[1;30m%tray%ON[0m ]") else (set "traynoti=%traynoti%[[1;30m%tray%OFF[0m]"))
echo %traynoti%
%ifdef% DisableAppLocker echo %aplk%%summary_aplk%
%ifdef% CheckCIP %msg% "%cippol%cip:[%cip%] [1;30mp7b:[%psb%][0m" "%cippol%cip:[%cip%] [1;30mp7b:[%psb%][0m"
pause>nul 2>&1
exit /b

:CheckGuardStatus
set "DefVBS="&set "DefVBSreg="&set "DefVBSps="&set "DefHVCIps="&set "DefVBSLock="&set "DefLsa="&set "DefLsaLock="&set "DefCred="&set "DefCredps="&set "DefCredLock="&set "hyperv="&set "hypervbcd="&set "hypervfeat="&set "hypervrun="
%find% "HypervisorPresent True" "%temp%\%AS%status.txt">nul 2>&1&&set hypervrun=1
%findstr% /r /c:"VBSStatus  *[12]" "%temp%\%AS%status.txt">nul 2>&1&&set DefVBSps=1
%find% ",1," "%temp%\%AS%status.txt">nul 2>&1&&set DefCredps=1
%find% ",2," "%temp%\%AS%status.txt">nul 2>&1&&set DefHVCIps=1
%bcdedit% /enum {current}|%findstr% /i /r /c:"hypervisorlaunchtype  *Auto" /c:"hypervisorlaunchtype  *On">nul 2>&1&&set hypervbcd=1
for %%s in (vmcompute vmms) do ((%rq% "HKLM\%scs%\%%s" /v "Start" 2>nul|%find% "0x4">nul 2>&1)||(%rq% "HKLM\%scs%\%%s" /v "Start">nul 2>&1&&set hypervfeat=1))
%ifdef% hypervbcd set "hyperv=1"
%ifdef% hypervfeat set "hyperv=1"
%ifdef% hypervrun set "hyperv=1"
(%rq% "HKLM\%hvci%" /v "%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSreg=1
(%rq% "HKLM\%sccd%" /v "%el%VirtualizationBasedSecurity" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSreg=1
(%rq% "HKLM\%spm%\Windows\DeviceGuard" /v "%el%VirtualizationBasedSecurity" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSreg=1
(%rq% "HKLM\%spm%\Windows\DeviceGuard" /v "HypervisorEnforcedCodeIntegrity" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSreg=1
%ifdef% DefVBSreg set DefVBS=1
%ifdef% DefVBSps  set DefVBS=1
(%rq% "HKLM\%hvci%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSLock=1
(%rq% "HKLM\%sccd%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefVBSLock=1
%ifNdef% DefVBSLock %ifNdef% DefVBSreg %ifdef% DefVBSps (
	%ifdef% hyperv (
		%ifdef% DefHVCIps set DefVBSLock=1
	) else (
		set DefVBSLock=1
	)
)
%ifdef% DefVBSLock %rq% "HKLM\%smw%\%cv%\RunOnce" /v "NeedRestart">nul 2>&1&&set DefVBSLock=
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPLBoot" 2>nul|%find% "0x2">nul 2>&1)&&set DefLsa=1
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPL" 2>nul|%find% "0x2">nul 2>&1)&&set DefLsa=1
(%rq% "HKLM\%spm%\Windows\System" /v "RunAsPPL" 2>nul|%find% "0x2">nul 2>&1)&&set DefLsa=1
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPLBoot" 2>nul|%find% "0x1">nul 2>&1)&&set DefLsaLock=1
(%rq% "HKLM\%scc%\Lsa" /v "RunAsPPL" 2>nul|%find% "0x1">nul 2>&1)&&set DefLsaLock=1
(%rq% "HKLM\%spm%\Windows\System" /v "RunAsPPL" 2>nul|%find% "0x1">nul 2>&1)&&set DefLsaLock=1
(%rq% "HKLM\%sccd%\Scenarios\KeyGuard\Status" /v "CredGuard%el%d" 2>nul|%find% "0x1">nul 2>&1)&&set DefCred=1
%ifdef% DefCredps set DefCred=1
%ifdef% DefCred (
	(%rq% "HKLM\%scc%\Lsa" /v "LsaCfgFlags" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
	(%rq% "HKLM\%spm%\Windows\DeviceGuard" /v "LsaCfgFlags" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
	(%rq% "HKLM\%sccd%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
	(%rq% "HKLM\%hvci%" /v "Locked" 2>nul|%find% "0x1">nul 2>&1)&&set DefCredLock=1
)
exit /b

:CheckUWPState
set "UWP=%~1"
set "UwpOut=%~2"
set "UwpFound="
set "UwpActive="
for /f "tokens=*" %%a in ('%rq% "%uwpsearch%" /f "*%UWP%*" /k 2^>nul ^| %findstr% /b /i "HKEY_"') do (
	set "UwpFound=1"
	set "UwpName=%%~nxa"
	%ifNdef% UwpActive call :CheckSingleUWP
)
%ifdef% UwpFound (%ifdef% UwpActive (set "%UwpOut%=1") else (set "%UwpOut%="))
exit /b

:CheckSingleUWP
set "pkgActive=1"
%rq% "HKLM\%appx%\Deprovisioned\%UwpName%">nul 2>&1&&set "pkgActive="
%rq% "HKLM\%appx%\EndOfLife\S-1-5-18\%UwpName%">nul 2>&1&&set "pkgActive="
%ifdef% pkgActive for /f "tokens=*" %%u in ('%rq% "HKLM\%appx%" ^| %findstr% /R /C:"S-1-5-21-" /C:"S-1-12-1-"') do (
	%rq% "HKLM\%appx%\EndOfLife\%%~nxu\%UwpName%">nul 2>&1&&set "pkgActive="
	%rq% "HKLM\%appx%\Deleted\EndOfLife\%%~nxu\%UwpName%">nul 2>&1&&set "pkgActive="
)
%ifdef% pkgActive set "UwpActive=1"
exit /b

:CheckASR
set "tok=%~1"
if "%tok:~-2%"=="=1" set /a ASRCount+=1
exit /b

:isProcess
%tasklist% /NH /FI "IMAGENAME eq %~1" 2>nul | %find% /I "%~1">nul 2>&1
exit /b %errorlevel%

:process_services
set "service_list=%~1"
set /a serv_count_running=0
set /a serv_count_enabled=0
set /a serv_count_disabled=0
set /a serv_count_total=0
> "%temp%\%AS%service_list.tmp" (
    for %%s in (%service_list%) do (
        call :process_service "%%s"
    )
)
if %serv_count_running%==0 if %serv_count_enabled%==0 if %serv_count_disabled%==0 (set serv_count_running=[1;35m%serv_count_running%[0m&set serv_count_enabled=[1;35m%serv_count_enabled%[0m&set serv_count_disabled=[1;35m%serv_count_disabled%[0m&exit /b)
if not %serv_count_running%==0 (set serv_count_running=[31m%serv_count_running%[0m) else (set serv_count_running=[1;30m%serv_count_running%[0m)
if not %serv_count_enabled%==0 (set serv_count_enabled=[33m%serv_count_enabled%[0m) else (set serv_count_enabled=[1;30m%serv_count_enabled%[0m)
if not %serv_count_disabled%==0 (set serv_count_disabled=[1;32m%serv_count_disabled%[0m) else (set serv_count_disabled=[1;30m%serv_count_disabled%[0m)
exit /b 

:process_service
set "service_name=%~1"
set "svc_state="
set "svc_start_type="
%sc% query "%service_name%" >nul 2>nul
if errorlevel 1 exit /b
set /a serv_count_total=serv_count_total+1
for /f "tokens=2 delims=:" %%i in ('%sc% query "%service_name%" ^| find "STATE"') do (
    for %%j in (%%i) do set "svc_state=%%j"
)
for /f "tokens=2 delims=:" %%i in ('%sc% qc "%service_name%" ^| find "START_TYPE"') do (
    for %%j in (%%i) do set "svc_start_type=%%j"
)
if /i "%service_name%"=="webthreatdefusersvc" if /i not "%svc_state%"=="RUNNING" (
    %sc% query | %findstr% /I /R /C:": *webthreatdefusersvc_" >nul 2>&1 && set "svc_state=RUNNING"
)
if "%svc_state%"=="RUNNING" (
    <nul set /p "=[31m%service_name%[0m "
    set /a serv_count_running=serv_count_running+1
    exit /b
)
if "%svc_start_type%"=="DISABLED" (
    <nul set /p "=[1;32m%service_name%[0m "
    set /a serv_count_disabled=serv_count_disabled+1
) else (
    <nul set /p "=[33m%service_name%[0m "
    set /a serv_count_enabled=serv_count_enabled+1
)
exit /b

:CIPoliciesCount
set /a cip=0
set /a psb=0
set "efi="
for %%a in (Z Y X W V U T S R Q P O N M L K J I H G F E D) do (%mountvol% %%a: /L >nul 2>&1 || if not exist %%a:\nul (set "efi=%%a:"&goto :FoundFreeDisk))
:FoundFreeDisk
%ifdef% efi (
	%mountvol% %efi% /s >nul 2>&1
	if exist "%efi%\EFI\Microsoft\Boot\CIPolicies\Active\*.cip" for /f %%a in ('dir "%efi%\EFI\Microsoft\Boot\CIPolicies\Active\*.cip" /b /a-d 2^>nul ^| %find% /c /v ""') do set /a cip+=%%a
	if exist "%efi%\EFI\Microsoft\Boot\*.p7b" for /f %%a in ('dir "%efi%\EFI\Microsoft\Boot\*.p7b" /b /a-d 2^>nul ^| %find% /c /v ""') do set /a psb+=%%a
	%mountvol% %efi% /d >nul 2>&1
)
if exist "%sysdir%CodeIntegrity\CIPolicies\Active\*.cip" for /f %%a in ('dir "%sysdir%CodeIntegrity\CIPolicies\Active\*.cip" /b /a-d 2^>nul ^| %find% /c /v ""') do set /a cip+=%%a
if exist "%sysdir%CodeIntegrity\*.p7b" for /f %%a in ('dir "%sysdir%CodeIntegrity\*.p7b" /b /a-d 2^>nul ^| %find% /c /v ""') do set /a psb+=%%a
if "%cip%"=="0" (set "cip=[1;32m%cip%[0m") else (set "cip=[36m%cip%[0m")
exit /b

:UnlockUEFI
cls
if not exist "%sysdir%SecConfig.efi" (
	echo.
	%msg% " File not found - unlocking is not possible!" " Файл не найден - разблокировка невозможна!"
	echo.
	echo  %sysdir%SecConfig.efi
	echo.
	%msg% "[4;1;30mPress any key to return...                                                        [0m" "[4;1;30mНажмите любую клавишу для возврата...                                             [0m"
	pause>nul 2>&1
	exit /b
)
set Item=
echo.
%msg% " The computer will be rebooted now" " Сейчас компьютер будет перезагружен"
%msg% " and you will be prompted to unlock manually" " и будет предложено отключить блокировку вручную"
%msg% " to do this, you will need to press F3." " для этого нужно будет нажать F3."
echo.
%msg% " [[33m1[0m] - [33mYes[0m [[33m0[0m] - [33mNo[0m" " [[33m1[0m] - [33mДа[0m [[33m0[0m] - [33mНет[0m"
echo.
%ifNdef% Lang (choice /C 01 /N /M "Reboot now?") else (choice /C 01 /N /M "Перезагрузиться сейчас?")
set "Item=%errorlevel%"
set loadoption=
if not [%Item%]==[2] exit /b
if "%~1"=="LSA" set "loadoption=DISABLE-LSA-PPL"
if "%~1"=="VBS" set "loadoption=DISABLE-VBS"
if "%~1"=="CG" set "loadoption=DISABLE-LSA-ISO"
if "%~1"=="ALL" set "loadoption=DISABLE-LSA-PPL,DISABLE-VBS,DISABLE-LSA-ISO"
if "%~1"=="ALLHV" set "loadoption=DISABLE-LSA-PPL,DISABLE-VBS,DISABLE-LSA-ISO"
set "efi="
for %%a in (Z Y X W V U T S R Q P O N M L K J I H G F E D) do (%mountvol% %%a: /L >nul 2>&1 || if not exist %%a:\nul (set "efi=%%a:"&goto :FoundFreeDiskUnlock))
:FoundFreeDiskUnlock
%ifNdef% efi (
	echo.
	%msg% " No free drive letter for EFI partition!" " Нет свободной буквы диска для раздела EFI!"
	echo.
	%msg% " Press any key to return..." " Нажмите любую клавишу для возврата..."
	pause>nul 2>&1
	exit /b
)
%mountvol% %efi% /s >nul 2>&1 && (
	md "%efi%\EFI\Microsoft\Boot">nul 2>&1
	copy /y "%sysdir%SecConfig.efi" "%efi%\EFI\Microsoft\Boot\SecConfig.efi">nul 2>&1
)
if not exist "%efi%\EFI\Microsoft\Boot\SecConfig.efi" (
	%mountvol% %efi% /d >nul 2>&1
	echo.
	%msg% " EFI partition not found or failed to copy SecConfig.efi!" " Раздел EFI не найден или не удалось скопировать SecConfig.efi!"
	echo.
	%msg% " Press any key to return..." " Нажмите любую клавишу для возврата..."
	pause>nul 2>&1
	exit /b
)
if "%~1"=="ALLHV" %bcdedit% /set hypervisorlaunchtype off >nul 2>&1
%rd% "HKLM\%sccd%" /v "HypervisorEnforcedCodeIntegrity" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "%el%VirtualizationBasedSecurity" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "RequirePlatformSecurityFeatures" /f>nul 2>&1
%rd% "HKLM\%sccd%" /v "Locked" /f>nul 2>&1
%rd% "HKLM\%hvci%" /f>nul 2>&1
%rd% "HKLM\%sccd%\Capabilities" /f>nul 2>&1
%rd% "HKLM\%scc%\Lsa" /v "LsaCfgFlags" /f>nul 2>&1
%rd% "HKLM\%scc%\Lsa" /v "RunAsPPL" /f>nul 2>&1
%rd% "HKLM\%scc%\Lsa" /v "RunAsPPLBoot" /f>nul 2>&1
%rd% "HKLM\%spm%\Windows\DeviceGuard" /v "LsaCfgFlags" /f>nul 2>&1
%rd% "HKLM\%smwci%\LSASS.exe" /v "AuditLevel" /f>nul 2>&1
%bcdedit% /create "{0cb3b571-2f2e-4343-a879-d86a476d7215}" /d DGOptOut /application osloader>nul 2>&1
%bcdedit% /set "{0cb3b571-2f2e-4343-a879-d86a476d7215}" path \EFI\Microsoft\Boot\SecConfig.efi>nul 2>&1
%bcdedit% /set "{bootmgr}" bootsequence "{0cb3b571-2f2e-4343-a879-d86a476d7215}">nul 2>&1
%bcdedit% /set "{0cb3b571-2f2e-4343-a879-d86a476d7215}" loadoptions %loadoption%>nul 2>&1
%bcdedit% /set "{0cb3b571-2f2e-4343-a879-d86a476d7215}" device partition=%efi%>nul 2>&1
if not "%loadoption%"=="DISABLE-LSA-PPL" %bcdedit% /set vsmlaunchtype off>nul 2>&1
%mountvol% %efi% /d >nul 2>&1
%manage-bde% -protectors %sys%: -%dl% -rebootcount 1 >nul 2>&1
cls
call :Reboot2Normal
exit /b

:CleanCaches
%msg% "Clean caches and logs..." "Очистка кэшей и логов..."
del /f /q /s "%sys%:\ProgramData\Microsoft\%wd%\Definition Updates\Backup\*.*">nul 2>&1
del /f /q /s "%sys%:\ProgramData\Microsoft\Windows Security Health\Logs\*.*">nul 2>&1
del /f /q /s "%sys%:\ProgramData\Microsoft\%wd%\Scans\*.bin">nul 2>&1
del /f /q /s "%sys%:\ProgramData\Microsoft\%wd%\Scans\*.bin64">nul 2>&1
del /f /q /s "%sys%:\ProgramData\Microsoft\%wd%\Scans\*.log">nul 2>&1
del /f /q "%sys%:\ProgramData\Microsoft\%wd%\Scans\mpcache*.*">nul 2>&1
del /f /q "%sys%:\ProgramData\Microsoft\%wd%\Scans\*.db*">nul 2>&1
del /f /q /s "%sys%:\ProgramData\Microsoft\%wd%\Scans\History\*.*">nul 2>&1
del /f /q /s "%sys%:\ProgramData\Microsoft\%wd%\Support\*.*">nul 2>&1
del /f /q "%temp%\MpCmdRun.log">nul 2>&1
del /f /q "%LOCALAPPDATA%\Temp\MpCmdRun.log">nul 2>&1
del /f /q "%sys%:\Windows\Temp\MpCmdRun.log">nul 2>&1
del /f /q "%sys%:\Windows\Temp\MpSigStub.log">nul 2>&1
exit /b

:ResetPlatform
set "NewPlatform="
%ifdef% TryBypassTamper set ResetPlatform=1
if exist "%pdwd%" for /d %%D in ("%pdwd%\*") do (if exist "%%D\MpCmdRun.exe" set NewPlatform=%%D)
for /f %%A in ("%build%") do if %%A geq 22000 (%ifdef% ResetPlatform %ifdef% NewPlatform (
	%ifNdef% DefTamper (%msg% "Reseting %df%er Platform..." "Сброс платформы Защитника...") else (%msg% "Reseting %df%er Platform [maybe slowly]..." "Сброс платформы Защитника [может быть медленно]...")
	if exist "%pfwd%\MpCmdRun.exe" ("%pfwd%\MpCmdRun.exe" -ResetPlatform>nul 2>&1)
))
exit /b

:StopInstances
%msg% "Terminating processes and stopping services..." "Завершение процессов и остановка служб..."
%ifdef% NotDisableSecHealth (
	set "procs='MsMpEng.exe','MsMpEngCP.exe','NisSrv.exe','smartscreen.exe','CHXSmartScreen.exe','MsSense.exe','SenseCncProxy.exe','MpCmdRun.exe','Mp%df%erCoreService.exe','%df%erAiPlatformHost.exe','%df%erAgentScan.exe','%df%erSessionHelper.exe','MdOdrMcpFilter.exe'"
	) else (
	set "procs='SecurityHealthService.exe','SecurityHealthHost.exe','SecHealthUI.exe','SecurityHealthSystray.exe','SecurityHealthSetup.exe','MsMpEng.exe','MsMpEngCP.exe','NisSrv.exe','smartscreen.exe','CHXSmartScreen.exe','MsSense.exe','SenseCncProxy.exe','MpCmdRun.exe','Mp%df%erCoreService.exe','%df%erAiPlatformHost.exe','%df%erAgentScan.exe','%df%erSessionHelper.exe','MdOdrMcpFilter.exe'"
)
%ifdef% NotDisableSecHealth (
	set "servs='Win%df%','MDCoreSvc','MsSecCore','WdNisSvc','Sense','webthreatdefsvc','webthreatdefusersvc','WdNisDrv','WdAiNisDrv','WdDevFlt','WdFilter','WdBoot','MsSecWfp','MsSecFlt','wtd','wesp','wespelam','KslD','MpKslDrv'"
	) else (
	%ifNdef% NotDisableWscsvc (
		set "servs='SecurityHealthService','Win%df%','MDCoreSvc','MsSecCore','WdNisSvc','Sense','SgrmBroker','webthreatdefsvc','webthreatdefusersvc','WdNisDrv','WdAiNisDrv','WdDevFlt','WdFilter','WdBoot','SgrmAgent','MsSecWfp','MsSecFlt','wtd','wesp','wespelam','KslD','MpKslDrv','wscsvc'"
	) else (
		set "servs='SecurityHealthService','Win%df%','MDCoreSvc','MsSecCore','WdNisSvc','Sense','SgrmBroker','webthreatdefsvc','webthreatdefusersvc','WdNisDrv','WdAiNisDrv','WdDevFlt','WdFilter','WdBoot','SgrmAgent','MsSecWfp','MsSecFlt','wtd','wesp','wespelam','KslD','MpKslDrv'"
	)
)
%ifdef% DisableAppLocker set "servs=%servs%,'AppID','AppIDSvc','applockerfltr'"
chcp 437 >nul 2>&1
%psc% -c "$p = @(%procs%); $s = @(%servs%); $fP = \"Name='\" + ($p -join \"' OR Name='\") + \"'\"; $fS = \"Name='\" + ($s -join \"' OR Name='\") + \"' OR Name LIKE 'webthreatdefusersvc\"+[char]37+\"' OR Name LIKE 'MpKsl\"+[char]37+\"'\"; for ($i=0; $i -lt 2; $i++) { Get-CimInstance Win32_Process -Filter $fP -EA 0 | Invoke-CimMethod -MethodName Terminate -EA 0 | Out-Null; Get-CimInstance Win32_Service -Filter $fS -EA 0 | Invoke-CimMethod -MethodName StopService -EA 0 | Out-Null }">nul 2>&1
chcp 65001 >nul 2>&1
exit /b

:StopTelemetry
%msg% "Stopping telemetry services..." "Остановка служб телеметрии..."
for %%s in (DiagTrack diagnosticshub.standardcollector.service InventorySvc ADPSvc whesvc wuqisvc) do %sc% stop %%~s>nul 2>&1
exit /b

:SetMpPreference
%msg% "Stopping protections..." "Остановка защит..."
chcp 437 >nul 2>&1
%psc% -c "Set-MpPreference -DisableRealtimeMonitoring $true">nul 2>&1
chcp 65001 >nul 2>&1
exit /b

:CheckAV
set "FiltersAV="&for /f "skip=2 tokens=1,2,3" %%a in ('%fltmc%') do if "%%b" neq "0" for /f "delims=. tokens=1" %%x in ("%%c") do if %%x GEQ 320000 if %%x LEQ 329999 echo %%a| %findstr% /I /X /V /C:"WdFilter" /C:"wesp" /C:"MpFilter" >nul && (%ifdef% FiltersAV (call set "FiltersAV=%%FiltersAV%% %%a") else (set "FiltersAV=%%a"))
%ifdef% FiltersAV (exit /b 1) else (exit /b 0)

:TpOff
%msg% "Disabling Tamper protection..." "Отключение Защиты от подделки..."
%msg% "The settings window will open and close automatically. Wait..." "Окно настроек откроется и закроется самостоятельно. Ожидайте..."
del /f /q "%sys%:\%ASN%off.ps1">nul 2>&1
chcp 437 >nul 2>&1
%psc% -c "$null|Out-File -FilePath '%sys%:\%ASN%off.ps1' -Encoding UTF8">nul 2>&1
chcp 65001 >nul 2>&1
echo Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms, System.Drawing >>"%sys%:\%ASN%off.ps1"
echo Add-Type ^@^" >>"%sys%:\%ASN%off.ps1"
echo using System; >>"%sys%:\%ASN%off.ps1"
echo using System.Collections.Generic; >>"%sys%:\%ASN%off.ps1"
echo using System.Diagnostics; >>"%sys%:\%ASN%off.ps1"
echo using System.Runtime.InteropServices; >>"%sys%:\%ASN%off.ps1"
echo using System.Text; >>"%sys%:\%ASN%off.ps1"
echo public class WinAPI { >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc enumProc, IntPtr lParam); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr hWndParent, EnumWindowsProc lpEnumFunc, IntPtr lParam); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern int GetClassName(IntPtr hWnd, StringBuilder text, int count); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hWnd); >>"%sys%:\%ASN%off.ps1"
echo [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId); >>"%sys%:\%ASN%off.ps1"
echo public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam); >>"%sys%:\%ASN%off.ps1"
echo public const uint WM_SYSCOMMAND = 0x0112; public const uint SC_CLOSE = 0xF060; public const int SW_RESTORE = 9; >>"%sys%:\%ASN%off.ps1"
echo public static IntPtr FindAppWindow(string processName, string frameClassName) { var procs = Process.GetProcessesByName(processName); if (procs.Length == 0) return IntPtr.Zero; var pids = new HashSet^<uint^>(); foreach (var p in procs) pids.Add((uint)p.Id); IntPtr foundHwnd = IntPtr.Zero; EnumWindows((hWnd, lParam) =^> { if (!IsWindowVisible(hWnd)) return true; StringBuilder cn = new StringBuilder(256); GetClassName(hWnd, cn, 256); if (cn.ToString() != frameClassName) return true; uint topPid; GetWindowThreadProcessId(hWnd, out topPid); if (pids.Contains(topPid)) { foundHwnd = hWnd; return false; } bool isTarget = false; EnumChildWindows(hWnd, (child, cp) =^> { uint cPid; GetWindowThreadProcessId(child, out cPid); if (pids.Contains(cPid)) { isTarget = true; return false; } return true; }, IntPtr.Zero); if (isTarget) { foundHwnd = hWnd; return false; } return true; }, IntPtr.Zero); return foundHwnd; } } >>"%sys%:\%ASN%off.ps1"
echo ^"^@ >>"%sys%:\%ASN%off.ps1"
echo function D { param($s) [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($s)) } >>"%sys%:\%ASN%off.ps1"
echo function RReg { param($Path, $Name) try { if (Test-Path $Path) { $v = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue; if ($v) { return @{ V = $v.$Name; E = $true } } } } catch {} return @{ V = 0; E = $false } } >>"%sys%:\%ASN%off.ps1"
echo function WReg { param($Path, $Name, $Value) try { if (-not (Test-Path $Path)) { $null = New-Item -Path $Path -Force } $null = Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type DWord -Force; return $true } catch { return $false } } >>"%sys%:\%ASN%off.ps1"
echo function DReg { param($Path, $Name) try { if (Test-Path $Path) { $null = Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue } ; return $true } catch { return $false } } >>"%sys%:\%ASN%off.ps1"
echo $RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' >>"%sys%:\%ASN%off.ps1"
echo $script:UacBackedUp = $false >>"%sys%:\%ASN%off.ps1"
echo function Backup { $cpba = RReg $RegPath 'ConsentPromptBehaviorAdmin'; $posd = RReg $RegPath 'PromptOnSecureDesktop'; $c = if ($cpba.E) { $cpba.V -band 0xFF } else { 0xFF }; $p = if ($posd.E) { $posd.V -band 0xFF } else { 0xFF }; if (-not (WReg $RegPath (D "VUFDU3RhdHVz") ($c -bor ($p -shl 8)))) { return $false }; $script:UacBackedUp = $true; return (WReg $RegPath 'ConsentPromptBehaviorAdmin' 0) -and (WReg $RegPath 'PromptOnSecureDesktop' 0) } >>"%sys%:\%ASN%off.ps1"
echo function Restore { $b = RReg $RegPath (D "VUFDU3RhdHVz"); if (-not $b.E) { $script:UacBackedUp = $false; return $false }; $c = $b.V -band 0xFF; $p = ($b.V -shr 8) -band 0xFF; if ($c -ne 0xFF) { $null = WReg $RegPath 'ConsentPromptBehaviorAdmin' $c } else { $null = DReg $RegPath 'ConsentPromptBehaviorAdmin' }; if ($p -ne 0xFF) { $null = WReg $RegPath 'PromptOnSecureDesktop' $p } else { $null = DReg $RegPath 'PromptOnSecureDesktop' }; $null = DReg $RegPath (D "VUFDU3RhdHVz"); $script:UacBackedUp = $false; return $true } >>"%sys%:\%ASN%off.ps1"
echo function WaitLoop { param([ScriptBlock]$Cond, [int]$Timeout) $sw = [System.Diagnostics.Stopwatch]::StartNew(); while ($sw.ElapsedMilliseconds -lt $Timeout) { $res = ^& $Cond; if ($res -is [bool] -and $res) { return $true }; if ($res -is [string] -or ($res -ne $null -and $res -ne $false)) { return $res }; Start-Sleep -Milliseconds 100; [System.Windows.Forms.Application]::DoEvents() }; return $false; } >>"%sys%:\%ASN%off.ps1"
echo function FindToggle { param($Root, [bool]$Last = $false) if ($Root -eq $null) { return $null }; $cond = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button); $found = $null; foreach ($b in $Root.FindAll([System.Windows.Automation.TreeScope]::Descendants, $cond)) { try { if ($b.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)) { if (-not $Last) { return $b }; $found = $b } } catch {} } return $found } >>"%sys%:\%ASN%off.ps1"
echo $script:Overlay = $null; function HideOverlay { if ($script:Overlay) { $script:Overlay.Close(); $script:Overlay.Dispose(); $script:Overlay = $null } } >>"%sys%:\%ASN%off.ps1"
echo try { $bounds = [System.Drawing.Rectangle]::Empty; foreach ($s in [System.Windows.Forms.Screen]::AllScreens) { $bounds = [System.Drawing.Rectangle]::Union($bounds, $s.Bounds) }; $f = New-Object System.Windows.Forms.Form -Property @{FormBorderStyle='None'; StartPosition='Manual'; Location=$bounds.Location; Size=$bounds.Size; BackColor=[System.Drawing.Color]::Black; TopMost=$true; ShowInTaskbar=$false; Opacity=0.01; Cursor=[System.Windows.Forms.Cursors]::WaitCursor}; $script:Overlay = $f; $f.Show(); [System.Windows.Forms.Application]::DoEvents(); $b = RReg $RegPath (D "VUFDU3RhdHVz"); if ($b.E) { $null = Restore } >>"%sys%:\%ASN%off.ps1"
echo $existingHwnd = [WinAPI]::FindAppWindow((D "U2VjSGVhbHRoVUk="), (D "QXBwbGljYXRpb25GcmFtZVdpbmRvdw==")); $wasAlreadyOpen = ($existingHwnd -ne [IntPtr]::Zero); >>"%sys%:\%ASN%off.ps1"
echo if ($wasAlreadyOpen) { if ([WinAPI]::IsIconic($existingHwnd)) { $null = [WinAPI]::ShowWindow($existingHwnd, [WinAPI]::SW_RESTORE) }; $null = [WinAPI]::SendMessage($existingHwnd, [WinAPI]::WM_SYSCOMMAND, [IntPtr][WinAPI]::SC_CLOSE, [IntPtr]::Zero); $null = WaitLoop -Cond { ([WinAPI]::FindAppWindow((D "U2VjSGVhbHRoVUk="), (D "QXBwbGljYXRpb25GcmFtZVdpbmRvdw=="))) -eq [IntPtr]::Zero } -Timeout 3000 } >>"%sys%:\%ASN%off.ps1"
echo try { $null = Start-Process "explorer.exe" -ArgumentList (D "d2luZG93c2RlZmVuZGVyOi8vdGhyZWF0c2V0dGluZ3M=") -PassThru -ErrorAction Stop } catch { exit 1 }; if ([WinAPI]::FindAppWindow((D "U2VjSGVhbHRoVUk="), (D "QXBwbGljYXRpb25GcmFtZVdpbmRvdw==")) -ne [IntPtr]::Zero) { Start-Sleep -Milliseconds 800 }; $script:readyHwnd = [IntPtr]::Zero; $wtr = WaitLoop -Cond { $ow = [System.Diagnostics.Process]::GetProcessesByName((D "T3BlbldpdGg=")); if ($ow.Count -gt 0) { foreach ($op in $ow) { try { $op.Kill() } catch {} }; return $true }; $hwnd = [WinAPI]::FindAppWindow((D "U2VjSGVhbHRoVUk="), (D "QXBwbGljYXRpb25GcmFtZVdpbmRvdw==")); if ($hwnd -ne [IntPtr]::Zero) { if ([WinAPI]::IsIconic($hwnd)) { $null = [WinAPI]::ShowWindow($hwnd, [WinAPI]::SW_RESTORE) }; try { $r = [System.Windows.Automation.AutomationElement]::FromHandle($hwnd); if ((FindToggle -Root $r -Last $true) -ne $null) { $script:readyHwnd = $hwnd; return $true } } catch {} } return $false } -Timeout 10000; if (-not $wtr -or $script:readyHwnd -eq [IntPtr]::Zero) { exit 1 }; Start-Sleep -Milliseconds 250; [System.Windows.Forms.Application]::DoEvents(); $root = [System.Windows.Automation.AutomationElement]::FromHandle($script:readyHwnd) >>"%sys%:\%ASN%off.ps1"
echo if (-not (Backup)) { exit 1 }; $bt = FindToggle -Root $root -Last $true; if (-not $bt) { exit 1 } >>"%sys%:\%ASN%off.ps1"
echo try { $tp = $bt.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern); $isOn = ($tp.Current.ToggleState -eq [System.Windows.Automation.ToggleState]::On); if ($isOn) { if (-not $bt.Current.IsEnabled) { exit 1 }; $tp.Toggle(); Start-Sleep -Milliseconds 500; [System.Windows.Forms.Application]::DoEvents(); $sok = WaitLoop -Cond { try { $tState = $bt.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern).Current.ToggleState; if ($tState -eq [System.Windows.Automation.ToggleState]::Off) { return $true }; $hwnd2 = [IntPtr]$root.Current.NativeWindowHandle; if ($hwnd2 -ne [IntPtr]::Zero) { $fr = [System.Windows.Automation.AutomationElement]::FromHandle($hwnd2); $ft = FindToggle -Root $fr -Last $true; if ($ft -ne $null -and $ft.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern).Current.ToggleState -eq [System.Windows.Automation.ToggleState]::Off) { return $true } } } catch {} return $false } -Timeout 10000; if (-not $sok) { exit 1 } } } catch { exit 1 } finally { $null = Restore } >>"%sys%:\%ASN%off.ps1"
echo if (-not $wasAlreadyOpen) { try { $hwnd = [IntPtr]$root.Current.NativeWindowHandle; if (-not [WinAPI]::IsWindow($hwnd)) { $hwnd = [IntPtr]::Zero } } catch { $hwnd = [IntPtr]::Zero }; if ($hwnd -ne [IntPtr]::Zero) { $null = [WinAPI]::SetForegroundWindow($hwnd); Start-Sleep -Milliseconds 100; $null = [WinAPI]::SendMessage($hwnd, [WinAPI]::WM_SYSCOMMAND, [IntPtr][WinAPI]::SC_CLOSE, [IntPtr]::Zero) } }; exit 0 } finally { if ($script:UacBackedUp) { $null = Restore }; HideOverlay } >>"%sys%:\%ASN%off.ps1"
chcp 437 >nul 2>&1
%psc% -f "%sys%:\%ASN%off.ps1"
set "tpErr=%errorlevel%"
chcp 65001 >nul 2>&1
del /f /q "%sys%:\%ASN%off.ps1">nul 2>&1
set "DefTamper="
(%rq% "HKLM\%smwd%\Features" /v "TamperProtection">nul 2>&1)&&((%rq% "HKLM\%smwd%\Features" /v "TamperProtection" 2>nul|%find% "0x4">nul 2>&1)&&set "DefTamper="||set DefTamper=1)||set "DefTamper="
%ifNdef% DefTamper %ifdef% AutoReboot2Safe (set "UseReboot2Safe="&set "AutoReboot2Safe=")
%ifdef% DefTamper (
	%msg% "[31mFailed to disable Tamper protection automatically.[0m" "[31mНе удалось автоматически отключить Защиту от подделки.[0m"
	%ifNdef% arg1 (%msg% "Press any key to continue..." "Нажмите любую клавишу для продолжения..."&pause>nul 2>&1)
	exit /b 1
)
exit /b %tpErr%

:Update
call :Header
echo.
set "verline="
%msg% " Checking availability github.com..." " Проверка доступности github.com..."
%curl% -skLRI "https://github.com" -o nul || (%msg% " [31mGithub.com unavailable for curl[0m" " [31mGithub.com не доступен для curl[0m"&echo.&pause&exit /b)
%msg% " Requesting data via api.github.com..." " Запрос данных через api.github.com..."
%curl% -#LRk https://api.github.com/repos/lz57005/AchillesScript/releases/latest -o "%~dp0latest.json" || (del /f /q "%~dp0latest.json" >nul 2>&1&%msg% " [31mError downloading JSON via api.github.com[0m" " [31mОшибка загрузки JSON через api.github.com[0m"&echo.&pause&exit /b) 
%msg% " Determining of the latest version..." " Определение последней версии..." 
%findstr% /i /C:"API rate limit exceeded" "%~dp0latest.json" >nul 2>&1 && (del /f /q "%~dp0latest.json" >nul 2>&1&%msg% " [31mGithub API request limit exceeded for your IP, try later[0m" " [31mПревышен лимит запросов API Github для вашего IP-адреса, попробуйте позже[0m"&echo.&pause&exit /b) 
for /f "usebackq delims=" %%L in (`%findstr% /rc:"\"tag_name\" *: *\".*\"" "%~dp0latest.json"`) do set "verline=%%L"&goto :gotver
:gotver
del /f /q "%~dp0latest.json" >nul 2>&1
if "%verline%"=="" %msg% " [31mError getting the latest version[0m" " [31mОшибка получения последней версии[0m"&echo.&pause&exit /b
for /f "tokens=1* delims=:" %%a in ("%verline%") do set "newver=%%b"
set "newver=%newver:,=%"
set "newver=%newver:"=%"
set "newver=%newver: =%"
if "%curver%"=="%newver%" %msg% " Your current version is %curver% latest, no updates" " Ваша текущая версия %curver% последняя, обновлений нет"&echo.&pause&exit /b
%msg% " [32mThe new [0m[34mver %newver%[0m[32m is available[0m" " [32mДоступна новая [0m[34mver %newver%[0m"
%msg% " [[32m1[0m] - [32mYes[0m [[31m0[0m] - [31mNo[0m" " [[32m1[0m] - [32mДа[0m [[31m0[0m] - [31mНет[0m"
%ifNdef% Lang (choice /C 01 /N /M "Update now?") else (choice /C 01 /N /M "Обновить сейчас?")
set "SubItem=%errorlevel%"
if not [%SubItem%] == [2] exit /b
%curl% -#LRk https://github.com/lz57005/AchillesScript/releases/download/%newver%/AchillesScript.cmd -o "%~dp0script.tmp" || (del /f /q "%~dp0script.tmp" >nul 2>&1&%msg% " [31mFailed to download the script from github.com[0m" " [31mОшибка загрузки скрипта с github.com[0m"&echo.&pause&exit /b)  
%findstr% /b /c:"::https://github.com/lz57005/AchillesScript" "%~dp0script.tmp" >nul 2>&1 || (del /f /q "%~dp0script.tmp" >nul 2>&1&%msg% " [31mError loading the script[0m" " [31mОшибка загрузки скрипта[0m"&echo.&pause&exit /b)
move /y "%~dp0script.tmp" "%Script%">nul 2>&1&&((start "" "%Script%")&exit)||(del /f /q "%~dp0script.tmp" >nul 2>&1&%msg% " [31mError loading the script[0m" " [31mОшибка загрузки скрипта[0m"&echo.&pause&exit /b)
exit /b

:Url
start "" "https://github.com/lz57005/AchillesScript"
exit /b