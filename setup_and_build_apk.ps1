$sdk = "C:\Users\Okan\AppData\Local\Android\Sdk"
$studio = "C:\Program Files\Android\Android Studio"
$flutter = "C:\Users\Okan\Desktop\flutter_windows_3.44.2-stable\flutter\bin\flutter.bat"
$zip = "$env:TEMP\cmdline-tools.zip"
$tmp = "$env:TEMP\cmdline-tools"
$dest = "$sdk\cmdline-tools\latest"

Write-Host "Setting environment variables..."
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $sdk, "User")
[Environment]::SetEnvironmentVariable("JAVA_HOME", "$studio\jbr", "User")
$env:ANDROID_HOME = $sdk
$env:JAVA_HOME = "$studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

# Download cmdline-tools
Write-Host "Downloading Android command line tools..."
Invoke-WebRequest -Uri "https://dl.google.com/android/repository/commandlinetools-win-latest.zip" -OutFile $zip -UseBasicParsing

# Extract
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
Expand-Archive -Path $zip -DestinationPath $tmp -Force

# Move to latest
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Copy-Item -Path "$tmp\cmdline-tools\*" -Destination $dest -Recurse -Force

# Accept licenses
Write-Host "Accepting Android SDK licenses..."
1..100 | ForEach-Object { "y" } | & "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" --licenses

# Install platform and build tools
Write-Host "Installing Android platform and build tools..."
& "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" "platforms;android-36" "build-tools;36.0.0"

# Configure Flutter
Write-Host "Configuring Flutter Android SDK..."
& $flutter config --android-sdk $sdk

# Build APK
Write-Host "Building APK..."
Push-Location "C:\Users\Okan\Desktop\Idle RPG"
& $flutter build apk
Pop-Location

Write-Host "Done. APK path: build\app\outputs\flutter-apk\app-release.apk"
