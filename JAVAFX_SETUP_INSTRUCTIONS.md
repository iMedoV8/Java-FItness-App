# JavaFX Runtime Setup Instructions

## Problem
You're seeing: "Error: JavaFX runtime components are missing, and are required to run this application"

## Why This Happens
JavaFX needs **native libraries** (`.dll` files on Windows) that aren't included in the basic `.jar` files. You need the full JavaFX SDK.

## Solution: Download JavaFX SDK Manually

### Step 1: Download JavaFX SDK
1. Go to: https://gluonhq.com/products/javafx/
2. Click "Download" button
3. Select:
   - **Version**: JavaFX 21.0.1 or later
   - **Operating System**: Windows
   - **Type**: SDK
4. Download the ZIP file (approx. 35-40 MB)

### Step 2: Extract to Project
1. Extract the downloaded ZIP file
2. You'll get a folder named `javafx-sdk-21.0.1` (or similar)
3. Move this entire folder to: `C:\Users\nuket\Desktop\Week 12 Project\WholeProject\`
4. The final path should be: `C:\Users\nuket\Desktop\Week 12 Project\WholeProject\javafx-sdk-21.0.1\`

### Step 3: Verify Structure
After extraction, you should see:
```
WholeProject/
├── javafx-sdk-21.0.1/
│   ├── lib/
│   │   ├── javafx.base.jar
│   │   ├── javafx.controls.jar
│   │   ├── javafx.graphics.jar
│   │   ├── javafx.fxml.jar
│   │   ├── *.dll files  ← THESE ARE CRITICAL!
│   │   └── ...
│   └── legal/
├── src/
├── lib/
└── run_app.bat
```

### Step 4: Run the Application
Once you've extracted the SDK, just run:
```batch
.\run_app.bat
```

## Alternative: Quick PowerShell Download
If you want to try the automatic download again, run this in PowerShell:
```powershell
# Download
Invoke-WebRequest -Uri 'https://download2.gluonhq.com/openjfx/21.0.1/openjfx-21.0.1_windows-x64_bin-sdk.zip' -OutFile 'javafx-sdk.zip'

# Extract
Expand-Archive -Path 'javafx-sdk.zip' -DestinationPath '.' -Force

# Cleanup
Remove-Item 'javafx-sdk.zip'
```

## Still Having Issues?
- Make sure the `javafx-sdk-21.0.1` folder exists in your project root
- Check that the `lib` subfolder contains both `.jar` AND `.dll` files
- The `.dll` files are platform-specific native libraries required for JavaFX to run
