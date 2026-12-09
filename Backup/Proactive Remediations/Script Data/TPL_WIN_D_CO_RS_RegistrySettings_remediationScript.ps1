
try {
    $regKeys = @()
    # Registry keys and values to check, ref field used for visibility of what the reg is doing
    $regKeys += [PSCustomObject]@{ name = 'EnableCertPaddingCheck'; path = 'HKLM:\Software\Microsoft\Cryptography\Wintrust\Config\'; value = 1; type = 'DWord'; ref = 'CVE-2013-3900 x86'}
    $regKeys += [PSCustomObject]@{ name = 'EnableCertPaddingCheck'; path = 'HKLM:\Software\Wow6432Node\Microsoft\Cryptography\Wintrust\Config\'; value = 1; type = 'DWord'; ref = 'CVE-2013-3900 x64'}

    foreach ($setting in $regKeys) {
        # check if the key exists at all
        if ((Get-Item $setting.path -ErrorAction Ignore).Property -contains $setting.name) {
            # as the key exists, sets the value
            if ((Get-ItemPropertyValue -Path $setting.Path -Name $setting.Name) -ne $setting.value) {
                Set-ItemProperty -Path $setting.Path -Name $setting.Name -Value $setting.value
            }
        }
        # creates the key and sets the value
        else {
            New-ItemProperty -Path $setting.Path -Name $setting.Name -Value $setting.value -PropertyType $setting.type -Force | Out-Null
        }
    }
    Write-Output "$($regKeys.Count) registry setting(s) have been set."
    exit 0
}
catch {
    Write-Error $_.Exception.Message
    exit 2000
}
