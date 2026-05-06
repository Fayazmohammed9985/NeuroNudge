$apiKey = $env:GROQ_API_KEY
if (-not $apiKey) { $apiKey = $env:VITE_GROQ_API_KEY }
if (-not $apiKey) { throw "Missing GROQ_API_KEY (or VITE_GROQ_API_KEY) in environment" }

$headers = @{ Authorization = "Bearer $apiKey" }

$bodyObj = @{
  model = 'llama-3.3-70b-versatile'
  messages = @(@{
    role = 'user'
    content = 'Explain the importance of fast language models'
  })
}

$body = $bodyObj | ConvertTo-Json -Depth 5

try {
  $resp = Invoke-RestMethod -Uri 'https://api.groq.com/openai/v1/chat/completions' -Method Post -Headers $headers -ContentType 'application/json' -Body $body
  $resp | ConvertTo-Json -Depth 10
} catch {
  Write-Output "ERROR: $($_.Exception.Message)"
  if ($_.Exception.Response -and $_.Exception.Response.GetResponseStream()) {
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    $reader.BaseStream.Position = 0
    $reader.DiscardBufferedData()
    $errBody = $reader.ReadToEnd()
    Write-Output $errBody
  }
}


