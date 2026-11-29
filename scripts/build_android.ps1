# Build APK release LifeStack — deux variantes :
#   .\build_android.ps1 -Mode full   → LifeStack complet (animations vfx + sons sfx)
#   .\build_android.ps1 -Mode lite   → LifeStack Lite (sans assets/vfx ni assets/sfx,
#                                      animations statiques, --dart-define=MTG_LITE=true)
# Les deux produisent des APK split-per-abi obfusqués.
param(
  [ValidateSet("full", "lite")]
  [string]$Mode = "full"
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

$jdk25 = "C:\Program Files\Microsoft\jdk-25.0.4.101-hotspot"
if (-not (Test-Path "$jdk25\bin\java.exe")) {
  $jdk25 = "D:\Users\Super\Tools\jdk-25.0.4.1+1"
}
if (-not (Test-Path "$jdk25\bin\java.exe")) {
  Write-Error "JDK 25 introuvable. Installez Microsoft OpenJDK 25+."
  exit 1
}

$env:JAVA_HOME = $jdk25
$env:ANDROID_HOME = "D:\Android\Sdk"
$env:ANDROID_SDK_ROOT = "D:\Android\Sdk"
Write-Host "JAVA_HOME=$env:JAVA_HOME"
& "$env:JAVA_HOME\bin\java.exe" -version

$pubspec = "pubspec.yaml"
$pubspecBak = "pubspec.yaml.buildbak"

if ($Mode -eq "lite") {
  # Sans les gros assets : on filtre pubspec.yaml, on restaure après le build.
  Copy-Item $pubspec $pubspecBak -Force
  Get-Content $pubspec |
    Where-Object { $_ -notmatch 'assets/vfx/|assets/sfx/' } |
    Set-Content "$pubspec.tmp" -Encoding UTF8
  Move-Item -Force "$pubspec.tmp" $pubspec
  Write-Host "pubspec lite (sans assets/vfx ni assets/sfx)"
}

try {
  Write-Host "flutter pub get..."
  flutter pub get

  $dartDefine = @()
  if ($Mode -eq "lite") { $dartDefine = @("--dart-define=MTG_LITE=true") }

  Write-Host "flutter build apk --release --flavor $Mode --split-per-abi --obfuscate..."
  flutter build apk --release --flavor $Mode --split-per-abi --obfuscate `
    --split-debug-info=build/app/outputs/symbols @dartDefine

  $apks = Get-ChildItem "build\app\outputs\flutter-apk\app-*-$Mode-release.apk" -ErrorAction SilentlyContinue
  if (-not $apks) {
    # repli si le suffixe de flavor n'est pas dans le nom de fichier
    $apks = Get-ChildItem "build\app\outputs\flutter-apk\app-*-release.apk" -ErrorAction SilentlyContinue
  }
  if ($apks) {
    foreach ($apk in $apks) {
      Write-Host ("OK [{0}] → {1} ({2:N1} Mo)" -f $Mode, (Resolve-Path $apk).Path, ($apk.Length / 1MB))
    }
  } else {
    Write-Error "APK introuvable. Vérifiez: flutter doctor (Android toolchain)."
  }
}
finally {
  if ($Mode -eq "lite" -and (Test-Path $pubspecBak)) {
    if (Test-Path $pubspec) { Remove-Item $pubspec -Force }
    Move-Item $pubspecBak $pubspec -Force
    flutter pub get | Out-Null
    Write-Host "pubspec.yaml restauré."
  }
}
