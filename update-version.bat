@echo off
chcp 65001 >nul
setlocal

set "FOLDER_NAME=mod"
set "DLL_NAME="
set "INFO_FILE=%FOLDER_NAME%\modinfo.json"
set "README_FILE=README.md"
set "OUTPUT_DIR=output"

echo Checking files...
echo.

if not exist "%INFO_FILE%" (
    echo [Error] %INFO_FILE% not found
    pause
    exit /b 1
)

for /f "delims=" %%F in ('dir /b /a-d "%FOLDER_NAME%\*.dll" 2^>nul') do (
    if not defined DLL_NAME set "DLL_NAME=%%~nF"
)

if not defined DLL_NAME (
    echo [Error] No DLL file found in %FOLDER_NAME%
    pause
    exit /b 1
)

echo Detected DLL: %DLL_NAME%.dll
echo.

for /f "tokens=*" %%a in (
    'powershell.exe -NoProfile -Command "(Get-Content -LiteralPath '%INFO_FILE%' | ConvertFrom-Json).version"'
) do set "MOD_VERSION=%%a"

if "%MOD_VERSION%"=="" (
    echo [Error] Failed to read the version from modinfo.json
    pause
    exit /b 1
)

echo Detected version: %MOD_VERSION%
echo.

if exist "%README_FILE%" (
    echo Checking changelog...

    powershell.exe -NoProfile -Command "$date = Get-Date -Format 'dd-MM-yyyy'; $newEntry = '# [' + '%MOD_VERSION%' + '] - ' + $date; $content = [System.IO.File]::ReadAllText('%README_FILE%'); if ($content.Contains($newEntry)) { Write-Host '[Info] An entry for this version and date already exists - skipping.'; } else { $newContent = $newEntry + \"`n`n\" + $content; [System.IO.File]::WriteAllText('%README_FILE%', $newContent, [System.Text.Encoding]::UTF8); Write-Host '[Success] A new changelog entry was added.'; }"

    if errorlevel 1 (
        echo [Error] Failed to update %README_FILE%
        pause
        exit /b 1
    )
)

if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

set "ZIP_NAME=%OUTPUT_DIR%\%DLL_NAME% %MOD_VERSION%.zip"

echo.
echo Starting cross-platform compression...

powershell.exe -NoProfile -Command "$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.IO.Compression; Add-Type -AssemblyName System.IO.Compression.FileSystem; $sourceRoot = (Resolve-Path -LiteralPath '%FOLDER_NAME%').Path; $destination = [System.IO.Path]::GetFullPath('%ZIP_NAME%'); if ([System.IO.File]::Exists($destination)) { [System.IO.File]::Delete($destination) }; $archive = $null; try { $archive = [System.IO.Compression.ZipFile]::Open($destination, [System.IO.Compression.ZipArchiveMode]::Create); Get-ChildItem -LiteralPath $sourceRoot -Recurse -File | ForEach-Object { $entryName = $_.FullName.Substring($sourceRoot.Length).TrimStart('\', '/').Replace('\', '/'); [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $_.FullName, $entryName, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null } } finally { if ($null -ne $archive) { $archive.Dispose() } }"

if errorlevel 1 (
    echo.
    echo [Error] Failed to create the mod archive.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Mod created: "%ZIP_NAME%"
echo [SUCCESS] Archive paths use Linux-compatible forward slashes.
pause

endlocal