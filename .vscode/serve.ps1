param(
    [switch]$OpenBrowser
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

if ($OpenBrowser) {
    $request = [System.Net.HttpWebRequest]::Create("http://localhost:8080/")
    $request.Timeout = 1500
    $existingResponse = $null
    $isPengebyRunning = $false

    try {
        $existingResponse = $request.GetResponse()
        $reader = New-Object System.IO.StreamReader($existingResponse.GetResponseStream())
        try {
            $isPengebyRunning = $reader.ReadToEnd().Contains("<title>Pengeby da</title>")
        } finally {
            $reader.Dispose()
        }
    } catch [System.Net.WebException] {
        $existingResponse = $_.Exception.Response
    } finally {
        if ($null -ne $existingResponse) {
            $existingResponse.Close()
        }
    }

    if ($isPengebyRunning) {
        Start-Process "http://localhost:8080"
        return
    }
    if ($null -ne $existingResponse) {
        throw "Port 8080 is already serving a different application."
    }
}

Write-Output "Starting Pengeby server..."
if ($null -eq ("PengebyHttpServer" -as [type])) {
    Add-Type -Path (Join-Path $PSScriptRoot "PengebyHttpServer.cs")
}

[PengebyHttpServer]::Run($root, [bool]$OpenBrowser)
