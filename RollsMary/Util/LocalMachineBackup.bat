@echo off

setlocal

REM -------------------------------- Setting -------------------------
SET WinRarDir=C:\Program Files\WinRAR
SET SrcDir=C:\Project\rollsmary
SET DesDir=\\acs-nas\Rollex_Dev
SET staffName=Jay
SET keepDays=3
REM ------------------------------------------------------------------

REM change to directory
cd %SrcDir%

REM Path to WinRAR executable in Program Files
set path="%WinRarDir%\";%path%

SET localRar="%SrcDir%\RollsMary_%DATE%.rar"
rar a -r %localRar% %SrcDir%

pushd %DesDir%
copy %localRar% %staffName%
popd 

cmd /c del %localRar%

REM -------------------- DROP OLD DATA -------------------------------
REM forfiles -p %DesDir% -s -m *.* -d %keepDays% -c "cmd /c del @path"
REM ------------------------------------------------------------------