param(
    [string] $ScoopPath = "$env:USERPROFILE/scoop/apps/scoop/current"
)

Describe 'ZeroHook manifest' {
    BeforeAll {
        . "$ScoopPath/lib/json.ps1"
        Add-Type -Path "$ScoopPath/supporting/validator/bin/Scoop.Validator.dll"
        $manifestPath = "$PSScriptRoot/../bucket/zerohook.json"
        $manifest = Get-Content -LiteralPath $manifestPath -Raw -ErrorAction Stop | ConvertFrom-Json

        function Get-ZeroHookVersion([string] $page) {
            $selected = json_path $page $manifest.checkver.jsonpath $null $false $false
            [regex]::Match("$selected", $manifest.checkver.regex).Groups['version'].Value
        }
    }

    It 'validates against the installed Scoop schema' {
        $validator = New-Object Scoop.Validator("$ScoopPath/schema.json", $true)
        $validator.Validate($manifestPath) | Should Be $true
        $validator.Errors.Count | Should Be 0
    }

    It 'provides the official x64 executable with a command and Start menu shortcut' {
        $manifest.version | Should Match '^[0-9]+\.[0-9]+\.[0-9]+$'
        $manifest.homepage | Should Be 'https://github.com/GS-ZeroHook/ZeroHook'
        $manifest.license | Should Be 'GPL-3.0-only'
        @($manifest.architecture.PSObject.Properties.Name) -join ',' | Should Be '64bit'
        $manifest.architecture.'64bit'.url | Should Be "https://github.com/GS-ZeroHook/ZeroHook/releases/download/v$($manifest.version)/ZeroHook.exe"
        $manifest.architecture.'64bit'.hash | Should Match '^[a-f0-9]{64}$'
        $manifest.bin | Should Be 'ZeroHook.exe'
        $manifest.shortcuts.Count | Should Be 1
        $manifest.shortcuts[0][0] | Should Be 'ZeroHook.exe'
        $manifest.shortcuts[0][1] | Should Be 'ZeroHook'
    }

    It 'only copies the executable without running system changes or touching external state' {
        $manifest.extract_dir | Should BeNullOrEmpty
        $manifest.depends | Should BeNullOrEmpty
        $manifest.persist | Should BeNullOrEmpty
        $manifest.installer | Should BeNullOrEmpty
        $manifest.uninstaller | Should BeNullOrEmpty
        $manifest.pre_install | Should BeNullOrEmpty
        $manifest.post_install | Should BeNullOrEmpty
        $manifest.pre_uninstall | Should BeNullOrEmpty
        $manifest.post_uninstall | Should BeNullOrEmpty
        $manifest.env_set | Should BeNullOrEmpty
    }

    It 'uses the executable digest from the versioned release instead of the script or checksum asset' {
        $update = $manifest.autoupdate.architecture.'64bit'
        $update.url.Replace('$version', $manifest.version) | Should Be $manifest.architecture.'64bit'.url
        $update.hash.url | Should Be 'https://api.github.com/repos/GS-ZeroHook/ZeroHook/releases/tags/v$version'
        $page = @{ assets = @(
            @{ name = 'ZeroHook.ps1'; digest = 'sha256:' + ('a' * 64) }
            @{ name = 'ZeroHook.exe'; digest = 'sha256:' + ('b' * 64) }
            @{ name = 'SHA256SUMS.txt'; digest = 'sha256:' + ('c' * 64) }
        ) } | ConvertTo-Json -Depth 4
        $jsonpath = $update.hash.jsonpath.Replace('$basename', 'ZeroHook.exe')
        json_path $page $jsonpath $null $false $true | Should Be ('sha256:' + ('b' * 64))
        json_path '{"assets":[]}' $jsonpath $null $false $true | Should BeNullOrEmpty
    }

    It 'tracks the stable GitHub release containing the executable without custom scripts' {
        $manifest.checkver.github | Should Be 'https://api.github.com/repos/GS-ZeroHook/ZeroHook/releases/latest'
        $manifest.checkver.script | Should BeNullOrEmpty
    }

    It 'selects <expected> from tag <tag> and asset <asset>' -TestCases @(
        @{ tag = 'v1.3.8'; asset = 'ZeroHook.exe'; expected = '1.3.8' }
        @{ tag = 'v12.34.567'; asset = 'ZeroHook.exe'; expected = '12.34.567' }
        @{ tag = 'v1.3.8'; asset = 'ZeroHook.ps1'; expected = '' }
        @{ tag = 'v1.3.8'; asset = 'SHA256SUMS.txt'; expected = '' }
        @{ tag = 'v1.3.8'; asset = 'ZeroHook.exe.sha256'; expected = '' }
        @{ tag = 'v1.3.8'; asset = 'ZeroHook.exe.zip'; expected = '' }
        @{ tag = 'v1.3.8'; asset = 'ZeroHook.exe.bak'; expected = '' }
        @{ tag = 'v1.4.0-rc.1'; asset = 'ZeroHook.exe'; expected = '' }
        @{ tag = 'nightly'; asset = 'ZeroHook.exe'; expected = '' }
        @{ tag = 'v1.3'; asset = 'ZeroHook.exe'; expected = '' }
        @{ tag = 'v1.3.8.1'; asset = 'ZeroHook.exe'; expected = '' }
    ) {
        param($tag, $asset, $expected)
        $page = @{ assets = @(@{ browser_download_url = "https://github.com/GS-ZeroHook/ZeroHook/releases/download/$tag/$asset" }) } | ConvertTo-Json -Depth 4
        Get-ZeroHookVersion $page | Should Be $expected
    }

    It 'finds the executable among the other release assets and stops when it is absent' {
        $page = @{ assets = @(
            @{ browser_download_url = 'https://github.com/GS-ZeroHook/ZeroHook/releases/download/v1.3.8/ZeroHook.ps1' }
            @{ browser_download_url = 'https://github.com/GS-ZeroHook/ZeroHook/releases/download/v1.3.8/ZeroHook.exe' }
            @{ browser_download_url = 'https://github.com/GS-ZeroHook/ZeroHook/releases/download/v1.3.8/SHA256SUMS.txt' }
        ) } | ConvertTo-Json -Depth 4
        Get-ZeroHookVersion $page | Should Be '1.3.8'
        Get-ZeroHookVersion '{"assets":[]}' | Should BeNullOrEmpty
    }
}
