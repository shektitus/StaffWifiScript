$onStaffNetwork = ((netsh.exe wlan show interfaces) -match '\s{2,}:\s' -replace '.*:\s', '') | Where-Object { $_ -match 'BACI\s.*\s-\sStaff' }

$nonStaffNetworks = ((netsh.exe wlan show profiles) -match '\s{2,}:\s' -replace '.*:\s', '') |
    Where-Object { $_ -notmatch 'BACI\s.*\s-\sStaff' }


if (-not $onStaffNetwork) {
    Write-Host "You're not on a staff network. Finding a staff network..."
    $staffNetworksList = netsh.exe wlan show networks | Select-String "SSID" | Where-Object { $_ -match 'BACI\s.*\s-\sStaff' }
    if ($staffNetworksList.Count -gt 0) {
        Write-Host "Staff network found. Connecting..."
        netsh wlan connect name="$staffNetworksList[0]"
        Write-Host "Connected to staff network"
    } else {
        Write-Host "Unable to find a staff network. Please try again later."
        return
    }

} else {
    Write-Host "Connected to staff network"
}

Write-Host "Deleting all non-staff networks"
foreach ($profile in $nonStaffNetworks) {
    Write-Host "Deleting $profile network"
    netsh.exe wlan delete profile name="$profile"
}
Write-Host "Completed successfully"