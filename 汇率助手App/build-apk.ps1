# 汇率助手 APK 构建脚本（无 Gradle，直接 aapt2 + javac + d8 + apksigner）
# 用法： pwsh -File .\build-apk.ps1
param(
  [string]$Toolchain = 'C:\Users\zipfu\AppData\Local\AndroidToolchain',
  [string]$Out = ''
)

$ErrorActionPreference = 'Stop'
$proj = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $proj

$jdkDir = Get-ChildItem "$Toolchain\x_jdk" -Directory | Select-Object -First 1
if(-not $jdkDir){ throw "找不到 JDK：$Toolchain\x_jdk" }
$javaHome = $jdkDir.FullName
$bt = "$Toolchain\sdk\build-tools\34.0.0"
$aj = "$Toolchain\sdk\platforms\android-34\android.jar"
if(-not (Test-Path $aj)){ throw "找不到 android.jar：$aj" }

$env:JAVA_HOME = $javaHome
$env:PATH = "$javaHome\bin;$env:PATH"

$build = Join-Path $proj 'build'
if(Test-Path $build){ Remove-Item $build -Recurse -Force }
New-Item -ItemType Directory -Force -Path "$build\gen", "$build\classes", "$build\dex" | Out-Null

Write-Output '[1/8] aapt2 compile'
& "$bt\aapt2.exe" compile --dir res -o "$build\res.zip"
if($LASTEXITCODE -ne 0){ throw 'aapt2 compile failed' }

Write-Output '[2/8] aapt2 link'
& "$bt\aapt2.exe" link -o "$build\base.apk" -I $aj --manifest AndroidManifest.xml -R "$build\res.zip" --java "$build\gen" --auto-add-overlay -A assets
if($LASTEXITCODE -ne 0){ throw 'aapt2 link failed' }

Write-Output '[3/8] javac'
$srcs = @()
$srcs += Get-ChildItem "$proj\java" -Recurse -Filter *.java | ForEach-Object { $_.FullName }
$srcs += Get-ChildItem "$build\gen" -Recurse -Filter *.java | ForEach-Object { $_.FullName }
& "$javaHome\bin\javac.exe" -encoding UTF-8 -source 8 -target 8 -bootclasspath $aj -d "$build\classes" $srcs
if($LASTEXITCODE -ne 0){ throw 'javac failed' }

Write-Output '[4/8] d8'
$classes = Get-ChildItem "$build\classes" -Recurse -Filter *.class | ForEach-Object { $_.FullName }
& "$bt\d8.bat" --lib $aj --min-api 23 --output "$build\dex" $classes
if($LASTEXITCODE -ne 0){ throw 'd8 failed' }

Write-Output '[5/8] merge dex'
Copy-Item "$build\base.apk" "$build\app-unsigned.apk"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$dexFile = Join-Path "$build\dex" 'classes.dex'
if(-not (Test-Path $dexFile)){ throw 'classes.dex 未生成' }
$zip = [System.IO.Compression.ZipFile]::Open("$build\app-unsigned.apk", 'Update')
[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $dexFile, 'classes.dex', [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
$zip.Dispose()

Write-Output '[6/8] zipalign'
& "$bt\zipalign.exe" -f -p 4 "$build\app-unsigned.apk" "$build\app-aligned.apk"
if($LASTEXITCODE -ne 0){ throw 'zipalign failed' }

Write-Output '[7/8] sign'
$ks = Join-Path $proj 'keystore\flowfx-release.jks'
if(-not (Test-Path $ks)){
  New-Item -ItemType Directory -Force -Path (Split-Path $ks) | Out-Null
  & "$javaHome\bin\keytool.exe" -genkeypair -v -keystore $ks -alias flowfx -keyalg RSA -keysize 2048 -validity 10950 `
    -storepass flowfx2026 -keypass flowfx2026 -storetype PKCS12 `
    -dname "CN=FlowFX, OU=Mobile, O=FlowFX, L=Fushun, ST=Liaoning, C=CN"
  if($LASTEXITCODE -ne 0){ throw 'keytool failed' }
}
if(-not $Out){ $Out = Join-Path (Split-Path $proj) '汇率助手-1.0.0.apk' }
& "$bt\apksigner.bat" sign --ks $ks --ks-key-alias flowfx --ks-pass pass:flowfx2026 --key-pass pass:flowfx2026 `
  --v1-signing-enabled true --v2-signing-enabled true --out $Out "$build\app-aligned.apk"
if($LASTEXITCODE -ne 0){ throw 'apksigner failed' }

Write-Output '[8/8] verify'
& "$bt\apksigner.bat" verify --print-certs $Out
if($LASTEXITCODE -ne 0){ throw 'apksigner verify failed' }

$fi = Get-Item $Out
Write-Output ('APK: ' + $fi.FullName + '  ' + [math]::Round($fi.Length / 1MB, 2) + ' MB')
