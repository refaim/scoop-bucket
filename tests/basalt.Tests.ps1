param(
    [string] $ScoopPath = "$env:USERPROFILE/scoop/apps/scoop/current",
    [string] $HookPath
)

Describe 'Basalt Windows release' {
    BeforeAll {
        . "$ScoopPath/lib/json.ps1"
        . "$ScoopPath/lib/manifest.ps1"
        Add-Type -Path "$ScoopPath/supporting/validator/bin/Scoop.Validator.dll"
        $manifestPath = "$PSScriptRoot/../bucket/basalt.json"
        $manifest = Get-Content -LiteralPath $manifestPath -Raw -ErrorAction Stop | ConvertFrom-Json
        $previousEnv = $env:UV_PROJECT_ENVIRONMENT

        # A file lets Pester measure the actual manifest hook with -CodeCoverage.
        if (!$HookPath) {
            $HookPath = "$TestDrive\pre-install.ps1"
            Set-Content -LiteralPath $HookPath -Value ($manifest.pre_install -join [Environment]::NewLine) -Encoding Ascii
        }
        (Get-Content -LiteralPath $HookPath -Raw).Trim() | Should Be ($manifest.pre_install -join [Environment]::NewLine)

        function uv {
            [void]$calls.Add(@{ Arguments = @($args); Environment = $env:UV_PROJECT_ENVIRONMENT })
            Set-Variable -Name LASTEXITCODE -Value $exitCode -Scope 1
        }

        function Get-BasaltVersion([object[]] $assets) {
            $page = @{ assets = $assets } | ConvertTo-Json -Depth 4
            $urls = json_path $page $manifest.checkver.jsonpath $null $false $false
            [regex]::Match("$urls", $manifest.checkver.regex).Groups['version'].Value
        }

        $prefix = 'https://github.com/jesdga95/basalt/releases/download'
        $x64 = @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/basalt-v1.12.3-windows-x64.zip" }
        $arm = @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/basalt-v1.12.3-windows-arm64.zip" }
    }

    BeforeEach {
        $calls = New-Object System.Collections.ArrayList
        $exitCode = 0
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        $dir = "$root\app with spaces"
        $persist_dir = "$root\persist with spaces"
        $data = "$persist_dir\user-data"
        $config = "$data\basalt_config.json"
        $env:UV_PROJECT_ENVIRONMENT = "$root\unrelated"
    }

    AfterEach {
        $env:UV_PROJECT_ENVIRONMENT = $previousEnv
    }

    It 'validates the manifest against the installed Scoop schema' {
        $validator = New-Object Scoop.Validator("$ScoopPath/schema.json", $true)
        $validator.Validate($manifestPath) | Should Be $true
        $validator.Errors.Count | Should Be 0
    }

    It 'exposes the four native commands and uses system cuBLAS without changing PATH' {
        $manifest.version | Should Match '^\d+\.\d+\.\d+$'
        $manifest.homepage | Should Be 'https://github.com/jesdga95/basalt'
        $manifest.license | Should Be 'MIT'
        ($manifest.architecture.PSObject.Properties.Name | Sort-Object) -join ',' | Should Be '64bit,arm64'
        $manifest.bin -join ',' | Should Be 'bin\basalt.exe,bin\basalt-bench.exe,bin\basalt-device.exe,bin\basalt-vision.exe'
        $manifest.depends | Should Be 'main/uv'
        $manifest.persist | Should Be 'user-data'
        $manifest.env_add_path | Should BeNullOrEmpty
        $manifest.env_set | Should BeNullOrEmpty
        $manifest.post_install | Should BeNullOrEmpty
        $manifest.notes -join ' ' | Should Match 'cublas64_13\.dll.*cublasLt64_13\.dll.*PATH'
        $manifest.notes -join ' ' | Should Match 'basalt doctor'
        $manifest.notes -join ' ' | Should Match ([regex]::Escape('basalt serve --config "$persist_dir\user-data\basalt_config.json"'))
    }

    It 'matches the Windows <cpu> zip, extraction directory and SHA-256 on update' -TestCases @(
        @{ arch = '64bit'; cpu = 'x64' }
        @{ arch = 'arm64'; cpu = 'arm64' }
    ) {
        param($arch, $cpu)
        $release = $manifest.architecture.$arch
        $update = $manifest.autoupdate.architecture.$arch
        $folder = "basalt-v$($manifest.version)-windows-$cpu"
        $release.url | Should Be "$prefix/v$($manifest.version)/$folder.zip"
        $release.extract_dir | Should Be $folder
        $release.hash | Should Match '^[a-f0-9]{64}$'
        $update.url.Replace('$version', '2.3.4') | Should Be "$prefix/v2.3.4/basalt-v2.3.4-windows-$cpu.zip"
        $update.extract_dir.Replace('$version', '2.3.4') | Should Be "basalt-v2.3.4-windows-$cpu"
        $hash = arch_specific 'hash' $manifest.autoupdate $arch
        $hash.url | Should Be 'https://api.github.com/repos/jesdga95/basalt/releases/tags/v$version'
        $page = @{ assets = @(
            @{ name = 'other.zip'; digest = 'sha256:' + ('a' * 64) }
            @{ name = "$folder.zip"; digest = 'sha256:' + ('b' * 64) }
        ) } | ConvertTo-Json -Depth 4
        $path = $hash.jsonpath.Replace('$basename', "$folder.zip")
        json_path $page $path $null $false $false | Should Be ('sha256:' + ('b' * 64))
        arch_specific 'env_add_path' $manifest $arch | Should BeNullOrEmpty
    }

    It 'accepts a stable pair of Windows archives in either order' {
        $manifest.checkver.github | Should Be 'https://api.github.com/repos/jesdga95/basalt/releases/latest'
        $other = @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/release.json" }
        Get-BasaltVersion @($x64, $other, $arm) | Should Be '1.12.3'
        Get-BasaltVersion @($arm, $x64) | Should Be '1.12.3'
    }

    It 'skips incomplete, mismatched and prerelease archives' {
        Get-BasaltVersion @() | Should BeNullOrEmpty
        Get-BasaltVersion @($x64) | Should BeNullOrEmpty
        Get-BasaltVersion @($arm) | Should BeNullOrEmpty
        Get-BasaltVersion @($arm, @{ state = 'starter'; browser_download_url = $x64.browser_download_url }) | Should BeNullOrEmpty
        Get-BasaltVersion @($x64, @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/basalt-v1.12.3-windows-arm64.zip.sha256" }) | Should BeNullOrEmpty
        Get-BasaltVersion @($x64, @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/basalt-v1.12.2-windows-arm64.zip" }) | Should BeNullOrEmpty
        Get-BasaltVersion @($arm, @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.2/basalt-v1.12.2-windows-x64.zip" }) | Should BeNullOrEmpty
        Get-BasaltVersion @(
            @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3-rc.1/basalt-v1.12.3-rc.1-windows-x64.zip" }
            @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3-rc.1/basalt-v1.12.3-rc.1-windows-arm64.zip" }
        ) | Should BeNullOrEmpty
    }

    It 'syncs only the private server environment and seeds the upstream example without models' {
        & $HookPath
        $calls.Count | Should Be 1
        $calls[0].Arguments -join '|' | Should Be "sync|--locked|--no-active|--directory|$dir"
        $calls[0].Environment | Should Be "$dir\.venv"
        $env:UV_PROJECT_ENVIRONMENT | Should Be "$root\unrelated"
        $seed = Get-Content -Raw -LiteralPath $config | ConvertFrom-Json
        [IO.File]::ReadAllBytes($config)[0] | Should Be 123
        $seed.version | Should Be 2
        $seed.models[0].model | Should Be 'models/Qwen4-35B-A3B-NVFP4.basalt'
        $seed.server.host | Should Be '127.0.0.1'
        $seed.server.port | Should Be 8080
        Test-Path -LiteralPath "$data\models" -PathType Container | Should Be $true
        @(Get-ChildItem -LiteralPath "$data\models").Count | Should Be 0
    }

    It 'preserves a replaced config, backups, totals and model packs on update' {
        New-Item -ItemType Directory -Path "$data\models" | Out-Null
        Set-Content -LiteralPath $config -Value '{"version":2,"custom":true}' -NoNewline
        Set-Content -LiteralPath "$data\basalt_config.prev.json" -Value 'previous' -NoNewline
        Set-Content -LiteralPath "$data\basalt_config.totals.json" -Value 'stats' -NoNewline
        Set-Content -LiteralPath "$data\models\sample.basalt" -Value 'pack' -NoNewline
        $env:UV_PROJECT_ENVIRONMENT = $null
        & $HookPath
        $calls.Count | Should Be 1
        $env:UV_PROJECT_ENVIRONMENT | Should BeNullOrEmpty
        Get-Content -Raw -LiteralPath $config | Should Be '{"version":2,"custom":true}'
        Get-Content -Raw -LiteralPath "$data\basalt_config.prev.json" | Should Be 'previous'
        Get-Content -Raw -LiteralPath "$data\basalt_config.totals.json" | Should Be 'stats'
        Get-Content -Raw -LiteralPath "$data\models\sample.basalt" | Should Be 'pack'
    }

    It 'stops on uv failure and restores the original environment' {
        $exitCode = 7
        { & $HookPath } | Should Throw 'uv sync failed'
        $env:UV_PROJECT_ENVIRONMENT | Should Be "$root\unrelated"
        Test-Path -LiteralPath $persist_dir | Should Be $false
    }
}
