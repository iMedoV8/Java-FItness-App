@echo off
REM Create bin directory if it doesn't exist
if not exist bin mkdir bin

REM Set JAVA_HOME to JDK 24 installation
set "JAVA_HOME=C:\Program Files\Java\jdk-24"
set "PATH=%JAVA_HOME%\bin;%PATH%"

REM Define JavaFX SDK path (pointing to user's existing installation)
set "JAVAFX_SDK=C:\Users\nuket\Desktop\javafx-sdk-25.0.1"

REM Check if JavaFX SDK exists
if not exist "%JAVAFX_SDK%\lib" (
    echo ERROR: JavaFX SDK not found at %JAVAFX_SDK%
    echo.
    echo Please follow the instructions in JAVAFX_SETUP_INSTRUCTIONS.md
    echo to download and extract the JavaFX SDK.
    echo.
    pause
    exit /b 1
)

REM Define paths
set "JAVAFX_PATH=%JAVAFX_SDK%\lib"
set "MSSQL_JAR=lib\mssql-jdbc-13.2.1.jre11.jar"

REM Compile the code
echo Compiling...
javac -d bin --module-path "%JAVAFX_PATH%" --add-modules javafx.controls,javafx.fxml -cp "%MSSQL_JAR%" -sourcepath src -Xlint:-this-escape src/app/App.java src/app/Main.java src/app/UserSession.java src/app/UserManager.java
if %errorlevel% neq 0 (
    echo Compilation failed.
    pause
    exit /b %errorlevel%
)

REM Compile all view controllers
echo Compiling controllers...
javac -d bin --module-path "%JAVAFX_PATH%" --add-modules javafx.controls,javafx.fxml -cp "%MSSQL_JAR%;bin" -sourcepath src src\view\auth\*.java src\view\home\*.java src\view\nutrition\*.java src\view\profile\*.java src\view\shared\*.java src\view\tracking\*.java src\view\workout\*.java >nul 2>&1
if %errorlevel% neq 0 (
    echo Controller compilation failed.
    pause
    exit /b %errorlevel%
)

REM Copy resources (db.properties, FXML, CSS)
echo Copying resources...
if not exist bin\config mkdir bin\config
copy /Y src\config\db.properties bin\config\db.properties >nul 2>&1
xcopy /Y /S /I src\view\*.fxml bin\view >nul 2>&1
xcopy /Y /S /I src\view\*.css bin\view >nul 2>&1

REM Run the application
echo Running JavaFX Application...
java --module-path "%JAVAFX_PATH%" --add-modules javafx.controls,javafx.fxml -cp "%MSSQL_JAR%;bin" app.App

pause
