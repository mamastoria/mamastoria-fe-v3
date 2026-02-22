#!/usr/bin/env pwsh

# Script to fix the freezed toJson() extra comma issue
# This script finds all .freezed.dart files and removes the extra comma from toJson() calls

Write-Host "Fixing freezed toJson() extra comma issue..." -ForegroundColor Green

$files = Get-ChildItem -Path "lib" -Filter "*.freezed.dart" -Recurse

$totalFixed = 0

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $originalContent = $content
    
    # Replace _$*ToJson(this, ) with _$*ToJson(this)
    $content = $content -replace '(_\$\w+ToJson\(this), \)', '$1)'
    
    if ($content -ne $originalContent) {
        Set-Content -Path $file.FullName -Value $content -NoNewline
        Write-Host "Fixed: $($file.FullName)" -ForegroundColor Yellow
        $totalFixed++
    }
}

Write-Host "`nTotal files fixed: $totalFixed" -ForegroundColor Green
Write-Host "Done!" -ForegroundColor Green
