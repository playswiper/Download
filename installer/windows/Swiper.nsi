Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"

Name "Swiper"
OutFile "native\Swiper-Windows-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Swiper"
InstallDirRegKey HKCU "Software\Swiper" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetDatablockOptimize on
Icon "installer\windows\swiper.ico"
UninstallIcon "installer\windows\swiper.ico"
BrandingText " "
ShowInstDetails nevershow
ShowUninstDetails nevershow
BGGradient 050505 111111 050505

!define MUI_ABORTWARNING
!define MUI_PAGE_HEADER_TEXT "Installing Swiper"
!define MUI_PAGE_HEADER_SUBTEXT " "
!define MUI_UNPAGE_HEADER_TEXT "Uninstalling Swiper"
!define MUI_UNPAGE_HEADER_SUBTEXT " "
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "installer\windows\swiper-small.bmp"
!define MUI_HEADERIMAGE_UNBITMAP "installer\windows\swiper-small.bmp"

; A single branded progress screen. No welcome, license, options, or finish wizard.
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_INSTFILES

Section "Install Swiper"
  SetOutPath "$INSTDIR"
  File /r "native\build\windows\x64\runner\Release\*.*"

  WriteRegStr HKCU "Software\Swiper" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Swiper" "DisplayName" "Swiper"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Swiper" "DisplayIcon" "$INSTDIR\swiper.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Swiper" "UninstallString" '"$INSTDIR\Uninstall Swiper.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Swiper" "Publisher" "Swiper"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Swiper" "DisplayVersion" "2.1.0"

  CreateDirectory "$SMPROGRAMS\Swiper"
  CreateShortcut "$SMPROGRAMS\Swiper\Swiper.lnk" "$INSTDIR\swiper.exe" "" "$INSTDIR\swiper.exe" 0
  CreateShortcut "$SMPROGRAMS\Swiper\Uninstall Swiper.lnk" "$INSTDIR\Uninstall Swiper.exe"
  CreateShortcut "$DESKTOP\Swiper.lnk" "$INSTDIR\swiper.exe" "" "$INSTDIR\swiper.exe" 0

  WriteUninstaller "$INSTDIR\Uninstall Swiper.exe"
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\Swiper.lnk"
  Delete "$SMPROGRAMS\Swiper\Swiper.lnk"
  Delete "$SMPROGRAMS\Swiper\Uninstall Swiper.lnk"
  RMDir "$SMPROGRAMS\Swiper"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Swiper"
  DeleteRegKey HKCU "Software\Swiper"
  RMDir /r "$INSTDIR"
SectionEnd
