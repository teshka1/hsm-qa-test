# Sends several temperature values to HSM (double sensor).
# The access key is taken from the HSM_KEY environment variable.
$key = $env:HSM_KEY
if (-not $key) { Write-Host "Set HSM_KEY first"; exit 1 }
$values = '21.5', '22.0', '23.5', '25.0', '24.1'
foreach ($v in $values) {
    Set-Content -Path body.json -Value ('{"path":"qa/temperature","value":' + $v + '}') -Encoding ascii
    curl.exe -k -s -X POST https://localhost/api/sensors/double -H "Key: $key" -H "Content-Type: application/json" --data "@body.json"
    Write-Host ""
    Start-Sleep -Seconds 2
}