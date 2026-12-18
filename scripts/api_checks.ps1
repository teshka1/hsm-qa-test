$key = $env:HSM_KEY
if (-not $key) { Write-Host "Set HSM_KEY first"; exit 1 }
$url = "https://localhost/api/sensors"

function SendCase($title, $type, $body, $useKey) {
    Set-Content -Path case.json -Value $body -Encoding ascii
    $h = @()
    if ($useKey) { $h = @("-H", "Key: $useKey") }
    $code = curl.exe -k -s -o resp.txt -w "%{http_code}" -X POST "$url/$type" @h -H "Content-Type: application/json" --data "@case.json"
    $text = Get-Content -Path resp.txt -Raw
    Write-Host ("[{0}] HTTP {1} | {2}" -f $title, $code, $text)
}

SendCase "double" "double" '{"path":"qa/t_double","value":1.5}' $key
SendCase "int" "int" '{"path":"qa/t_int","value":5}' $key
SendCase "bool" "bool" '{"path":"qa/t_bool","value":true}' $key
SendCase "string" "string" '{"path":"qa/t_string","value":"hello"}' $key
SendCase "no key" "double" '{"path":"qa/t_nokey","value":1}' $null
SendCase "wrong key" "double" '{"path":"qa/t_wrongkey","value":1}' "00000000-0000-0000-0000-000000000000"
SendCase "broken json" "double" '{"path":"qa/t_broken","value":' $key
SendCase "text in double" "double" '{"path":"qa/t_text","value":"abc"}' $key
SendCase "no path" "double" '{"value":1.5}' $key
SendCase "no value" "double" '{"path":"qa/t_novalue"}' $key
SendCase "zero" "double" '{"path":"qa/t_zero","value":0}' $key
SendCase "negative" "double" '{"path":"qa/t_neg","value":-15.5}' $key
SendCase "huge 1e308" "double" '{"path":"qa/t_huge","value":1e308}' $key
SendCase "too huge 1e309" "double" '{"path":"qa/t_huge2","value":1e309}' $key
SendCase "int on double path" "int" '{"path":"qa/t_double","value":5}' $key
SendCase "unknown type" "foo" '{"path":"qa/t_foo","value":1}' $key
