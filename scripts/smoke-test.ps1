$ErrorActionPreference = "Stop"
$baseUrl = "http://localhost:3000"
$failures = 0

function Pass([string]$msg) {
  Write-Host "PASS: $msg" -ForegroundColor Green
}

function Fail([string]$msg) {
  Write-Host "FAIL: $msg" -ForegroundColor Red
  $script:failures++
}

function Get-StatusCodeFromException($ex) {
  if ($ex.Response -and $ex.Response.StatusCode) {
    return [int]$ex.Response.StatusCode
  }
  return -1
}

Write-Host "=== Todo API Smoke Test ===" -ForegroundColor Cyan

# Pre-flight: ensure server is reachable.
try {
  Invoke-RestMethod -Method Get -Uri "$baseUrl/health" | Out-Null
} catch {
  Fail "Server is not reachable at $baseUrl. Start it with 'npm run dev' in another terminal."
  Write-Host "=== Smoke Test Complete ===" -ForegroundColor Cyan
  exit 1
}

# 1) Health
try {
  $health = Invoke-RestMethod -Method Get -Uri "$baseUrl/health"
  if ($health.status -eq "OK") {
    Pass "GET /health"
  } else {
    Fail "GET /health returned unexpected payload"
  }
} catch {
  Fail "GET /health request failed: $($_.Exception.Message)"
}

# 2) Create todo
$todoId = $null
try {
  $createBody = @{ title = "Workshop smoke test todo" } | ConvertTo-Json
  $created = Invoke-RestMethod -Method Post -Uri "$baseUrl/api/todos" -ContentType "application/json" -Body $createBody
  if ($created.success -and $created.data.id -and $created.data.title -eq "Workshop smoke test todo") {
    $todoId = $created.data.id
    Pass "POST /api/todos"
  } else {
    Fail "POST /api/todos returned unexpected payload"
  }
} catch {
  Fail "POST /api/todos request failed: $($_.Exception.Message)"
}

# 3) Get all todos
try {
  $all = Invoke-RestMethod -Method Get -Uri "$baseUrl/api/todos"
  if ($all.success -and $all.data.Count -ge 1) {
    Pass "GET /api/todos"
  } else {
    Fail "GET /api/todos returned no data"
  }
} catch {
  Fail "GET /api/todos request failed: $($_.Exception.Message)"
}

# 4) Get todo by id
if ($todoId) {
  try {
    $one = Invoke-RestMethod -Method Get -Uri "$baseUrl/api/todos/$todoId"
    if ($one.success -and $one.data.id -eq $todoId) {
      Pass "GET /api/todos/$todoId"
    } else {
      Fail "GET by id payload mismatch"
    }
  } catch {
    Fail "GET /api/todos/$todoId request failed: $($_.Exception.Message)"
  }
}

# 5) Update todo
if ($todoId) {
  try {
    $updateBody = @{ completed = $true } | ConvertTo-Json
    $updated = Invoke-RestMethod -Method Put -Uri "$baseUrl/api/todos/$todoId" -ContentType "application/json" -Body $updateBody
    if ($updated.success -and $updated.data.completed -eq $true) {
      Pass "PUT /api/todos/$todoId"
    } else {
      Fail "PUT did not update completed=true"
    }
  } catch {
    Fail "PUT /api/todos/$todoId request failed: $($_.Exception.Message)"
  }
}

# 6) Delete todo
if ($todoId) {
  try {
    $deleted = Invoke-RestMethod -Method Delete -Uri "$baseUrl/api/todos/$todoId"
    if ($deleted.success) {
      Pass "DELETE /api/todos/$todoId"
    } else {
      Fail "DELETE returned unexpected payload"
    }
  } catch {
    Fail "DELETE /api/todos/$todoId request failed: $($_.Exception.Message)"
  }
}

# 7) Confirm deleted => expect 404
if ($todoId) {
  try {
    Invoke-RestMethod -Method Get -Uri "$baseUrl/api/todos/$todoId" | Out-Null
    Fail "Expected 404 after delete, but GET succeeded"
  } catch {
    $statusCode = Get-StatusCodeFromException $_.Exception
    if ($statusCode -eq 404) {
      Pass "GET deleted todo returns 404"
    } else {
      Fail "Expected 404, got $statusCode"
    }
  }
}

# 8) Negative test: empty title => expect 400
try {
  $badBody = @{ title = "   " } | ConvertTo-Json
  Invoke-RestMethod -Method Post -Uri "$baseUrl/api/todos" -ContentType "application/json" -Body $badBody | Out-Null
  Fail "Expected 400 for empty title, but POST succeeded"
} catch {
  $statusCode = Get-StatusCodeFromException $_.Exception
  if ($statusCode -eq 400) {
    Pass "POST empty title returns 400"
  } else {
    Fail "Expected 400 for empty title, got $statusCode"
  }
}

# 9) Negative test: invalid id => expect 400
try {
  Invoke-RestMethod -Method Get -Uri "$baseUrl/api/todos/abc" | Out-Null
  Fail "Expected 400 for invalid id, but GET succeeded"
} catch {
  $statusCode = Get-StatusCodeFromException $_.Exception
  if ($statusCode -eq 400) {
    Pass "GET invalid id returns 400"
  } else {
    Fail "Expected 400 for invalid id, got $statusCode"
  }
}

Write-Host "=== Smoke Test Complete ===" -ForegroundColor Cyan
if ($failures -gt 0) {
  exit 1
}
exit 0
