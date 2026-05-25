# Test Multiple Gemini Models
$apiKey = "AIzaSyCMCyFtTmYaQ9NIf3hoJbmNH0yKz26tjYg"

$models = @(
    "gemini-pro",
    "gemini-1.5-pro",
    "gemini-1.5-flash",
    "gemini-1.5-flash-latest",
    "gemini-pro-vision"
)

Write-Host "Testing Gemini API with different models..." -ForegroundColor Cyan
Write-Host "================================================`n"

$headers = @{"Content-Type" = "application/json"}
$body = '{"contents": [{"parts": [{"text": "Hi"}]}]}'

foreach ($model in $models) {
    $url = "https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=$apiKey"
    Write-Host "Testing: $model" -NoNewline
    
    try {
        $response = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -Body $body -TimeoutSec 10
        Write-Host " ✅ WORKS!" -ForegroundColor Green
    } catch {
        $code = $_.Exception.Response.StatusCode.value__
        if ($code -eq 404) {
            Write-Host " ❌ Not Found (404)" -ForegroundColor Red
        } elseif ($code -eq 403) {
            Write-Host " ❌ Forbidden (403) - Invalid Key" -ForegroundColor Red
        } elseif ($code -eq 429) {
            Write-Host " ⚠️  Rate Limited (429)" -ForegroundColor Yellow
        } else {
            Write-Host " ❌ Error ($code)" -ForegroundColor Red
        }
    }
}

Write-Host "`n================================================"
Write-Host "If ALL models show 404 or 403, the API key is invalid."
Write-Host "Get a new key: https://aistudio.google.com/apikey" -ForegroundColor Cyan
