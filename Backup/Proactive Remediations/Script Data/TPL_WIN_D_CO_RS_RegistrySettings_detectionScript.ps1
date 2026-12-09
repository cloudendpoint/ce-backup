try {
    $remediationCount = 0
    $remediationNames = @()
    $regKeys = @()
    # Registry keys and values to check, ref field used for visibility of what the reg is doing
    $regKeys += [PSCustomObject]@{ name = 'EnableCertPaddingCheck'; path = 'HKLM:\Software\Microsoft\Cryptography\Wintrust\Config\'; value = 1; type = 'DWord'; ref = 'CVE-2013-3900 x86'}
    $regKeys += [PSCustomObject]@{ name = 'EnableCertPaddingCheck'; path = 'HKLM:\Software\Wow6432Node\Microsoft\Cryptography\Wintrust\Config\'; value = 1; type = 'DWord'; ref = 'CVE-2013-3900 x64'}

    foreach ($setting in $regKeys) {
        # check if the key exists at all
        if ((Get-Item $setting.path -ErrorAction Ignore).Property -contains $setting.name) {
            # as the key exists, check if the value is correct
            if ((Get-ItemPropertyValue -Path $setting.Path -Name $setting.Name) -ne $setting.value) {
                $remediationCount++
                $remediationNames += $setting.ref
            }
        }
        else {
            $remediationCount++
            $remediationNames += $setting.ref
        }
    }

    # check if remediation is needed
    if ($remediationCount -gt 0) {
        Write-Warning "$remediationCount registry setting(s) are incorrect for the following: $($remediationNames -join ', ')"
        exit 1
    }
    else {
        Write-Output "$remediationCount registry setting(s) are correct"
        exit 0
    }
}
catch {
    Write-Error $_.Exception.Message
    exit 2000
}