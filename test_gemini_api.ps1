# Test Gemini API Key
$apiKey = "AIzaSyCMCyFtTmYaQ9NIf3hoJbmNH0yKz26tjYg"
$testUrl = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey"

Write-Host "Testing Gemini API Key..." -ForegroundColor Cyan

$headers = @{
    "Content-Type" = "application/json"
}

$body = @"
{
    "contents": [{
        "parts": [{
            "text": "Say hello"
        }]
    }]
}
"@

try {
    $response = Invoke-RestMethod -Uri $testUrl -Method Post -Headers $headers -Body $body -TimeoutSec 15
    Write-Host "`n✅ API Key is VALID and WORKING!" -ForegroundColor Green
    Write-Host "Response received from Gemini AI" -ForegroundColor Green
} catch {
    Write-Host "`n❌ API Key FAILED!" -ForegroundColor Red
    Write-Host "Status Code: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Yellow
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Yellow
    
    if ($_.Exception.Response.StatusCode.value__ -eq 403) {
        Write-Host "`n⚠️  Key is INVALID or EXPIRED" -ForegroundColor Red
        Write-Host "Get a new key from: https://aistudio.google.com/apikey" -ForegroundColor Cyan
    } elseif ($_.Exception.Response.StatusCode.value__ -eq 429) {
        Write-Host "`n⚠️  Rate limit exceeded" -ForegroundColor Red
    } else {
        Write-Host "`n⚠️  Network or API issue" -ForegroundColor Red
    }
}
