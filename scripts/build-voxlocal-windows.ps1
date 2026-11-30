$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location (Join-Path $Root 'voxlocal')
flutter create --project-name voxlocal --platforms windows .
python (Join-Path $Root 'scripts/prepare_voxlocal_flutter.py') windows
Set-Location $Root
rustup target add x86_64-pc-windows-msvc
cargo build --release -p voxlocal-engine --target x86_64-pc-windows-msvc
Set-Location (Join-Path $Root 'voxlocal')
flutter pub get
flutter build windows --release
$RustDll = Join-Path $Root 'target/x86_64-pc-windows-msvc/release/voxlocal_engine.dll'
$Runner = Join-Path $Root 'voxlocal/build/windows/x64/runner/Release'
Copy-Item $RustDll (Join-Path $Runner 'voxlocal_engine.dll') -Force
Write-Host "Windows app: $Runner/voxlocal.exe"

$Iscc = Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6/ISCC.exe'
if (-not (Test-Path $Iscc)) { throw 'Install Inno Setup 6 to build the Windows installer.' }
& $Iscc (Join-Path $Root 'scripts/voxlocal-windows.iss')
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE" }
Write-Host "Windows installer: $Root/voxlocal/build/VoxLocal-Setup-x64.exe"
