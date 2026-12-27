# Set:   IPv4 DNS = 1.1.1.1 (DoH kapali) + 1.0.0.1 (DoH acik, otomatik sablon)
# Reset: yalnizca bu DNS'i kullanan bagdastiricilari otomatige (DHCP) dondurur
param([Parameter(Mandatory)][ValidateSet('Set','Reset')][string]$Action)
$ErrorActionPreference = 'Stop'

$dns = @('1.1.1.1', '1.0.0.1')
$dohRoot = 'HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\InterfaceSpecificParameters'

function Get-DohPath($Adapter, $Ip) {
    "$dohRoot\$($Adapter.InterfaceGuid)\DohInterfaceSettings\Doh\$Ip"
}
function Remove-Doh($Adapter) {
    foreach ($ip in $dns) {
        $p = Get-DohPath $Adapter $ip
        if (Test-Path $p) { Remove-Item $p -Recurse -Force }
    }
}

try {
    $adapters = @(Get-NetAdapter -Physical)
    if ($Action -eq 'Set') {
        $adapters = @($adapters | Where-Object { $_.Status -eq 'Up' })
        if ($adapters.Count -eq 0) { throw 'Bagli ag bagdastiricisi bulunamadi.' }
        $win11 = [Environment]::OSVersion.Version.Build -ge 22000

        foreach ($a in $adapters) {
            Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $dns
            Remove-Doh $a
            if ($win11) {
                $p = Get-DohPath $a '1.0.0.1'
                New-Item -Path $p -Force | Out-Null
                # 1 = Acik (otomatik sablon), duz metne donus kapali
                New-ItemProperty -Path $p -Name 'DohFlags' -Value 1 -PropertyType QWord -Force | Out-Null
            }
            Write-Host "  $($a.Name): 1.1.1.1 / 1.0.0.1"
        }
        if (-not $win11) { Write-Host '  Not: DoH icin Windows 11 gerekir, bu adim atlandi.' }
    }
    else {
        foreach ($a in $adapters) {
            $cur = (Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
            if (($cur -join ',') -eq ($dns -join ',')) {
                netsh interface ipv4 set dnsservers name=$($a.ifIndex) source=dhcp | Out-Null
                if ($LASTEXITCODE -ne 0) { throw "$($a.Name) icin DNS sifirlanamadi." }
                Remove-Doh $a
                Write-Host "  $($a.Name): otomatik"
            }
        }
    }
    Clear-DnsClientCache
    exit 0
}
catch {
    Write-Host "  $($_.Exception.Message)"
    exit 1
}
