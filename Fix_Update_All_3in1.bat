@echo off
chcp 65001 >nul
title 윈도우11 업데이트 3종 통합 삭제 및 차단

:: 1. 관리자 권한 확인 및 강제 권한 상승
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 관리자 권한이 필요합니다. 관리자 권한으로 자동 전환합니다...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo =========================================================
echo  Windows 11 업데이트 3종 통합 삭제 및 영구 차단 도구
echo  대상: KB5127648, KB5127936, KB5132061
echo =========================================================
echo.
echo [안내] 각 업데이트마다 팝업창이 나타납니다.
echo - "제거하시겠습니까?" 창이 뜨면 [예]를 눌러주세요.
echo - "설치되어 있지 않습니다" 창이 뜨면 [확인]을 눌러 넘어가세요.
echo - 모든 작업이 끝날 때까지 이 검은색 창을 닫지 마세요.
echo.

:: 2. 3종 업데이트 순차 삭제
echo [1/4] KB5127648 삭제 확인 중...
start /wait wusa /uninstall /kb:5127648 /norestart

echo [2/4] KB5127936 삭제 확인 중...
start /wait wusa /uninstall /kb:5127936 /norestart

echo [3/4] KB5132061 삭제 확인 중...
start /wait wusa /uninstall /kb:5132061 /norestart

echo.
echo [4/4] 3종 업데이트가 다시 설치되지 않도록 영구 차단(숨김) 중...
echo (네트워크 상태에 따라 1~2분 정도 소요될 수 있습니다. 잠시만 기다려주세요.)

:: 3. PowerShell 일괄 숨김 처리
powershell -NoProfile -ExecutionPolicy Bypass -Command "$kbs = @('KB5127648','KB5127936','KB5132061'); try { $session = New-Object -ComObject Microsoft.Update.Session; $searcher = $session.CreateUpdateSearcher(); $results = $searcher.Search('IsInstalled=0'); $found = $false; foreach ($u in $results.Updates) { foreach ($kb in $kbs) { if ($u.Title -like ('*' + $kb + '*')) { $u.IsHidden = $true; Write-Host ('-> [차단 완료] ' + $u.Title) -ForegroundColor Green; $found = $true } } }; if (-not $found) { Write-Host '-> [안내] 현재 다운로드 대기 중인 대상 업데이트가 없습니다.' -ForegroundColor Yellow } } catch { Write-Host '-> [오류] Windows Update 확인 중 문제가 발생했습니다.' -ForegroundColor Red }"

echo.
echo =========================================================
echo  모든 작업이 완료되었습니다!
echo  1분(60초) 후 컴퓨터가 자동으로 강제 재부팅됩니다.
echo  열려있는 문서나 작업 내용이 있다면 지금 저장해 주세요.
echo =========================================================

:: 4. 1분(60초) 뒤 강제 재부팅 예약
shutdown /r /f /t 60 /c "자인컴 오류 해결 패치가 완료되었습니다. 1분 뒤 컴퓨터가 자동으로 재부팅됩니다."

:: 5. 화면 중앙에 알림 팝업 띄우기 (재부팅 타이머는 이미 백그라운드에서 진행됨)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('업데이트 삭제 및 차단 작업이 모두 완료되었습니다.' + [Environment]::NewLine + [Environment]::NewLine + '1분 뒤 컴퓨터가 자동으로 재부팅됩니다.' + [Environment]::NewLine + '저장하지 않은 작업이 있다면 지금 바로 저장해 주세요.', '자동 재부팅 안내', 'OK', 'Warning')"