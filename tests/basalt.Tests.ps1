param(
    [string] $ScoopPath = "$env:USERPROFILE/scoop/apps/scoop/current",
    [string] $HookPath
)

Describe 'Basalt Windows release' {
    BeforeAll {
        . "$ScoopPath/lib/json.ps1"
        . "$ScoopPath/lib/manifest.ps1"
        . "$ScoopPath/lib/versions.ps1"
        . "$ScoopPath/lib/autoupdate.ps1"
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
            [void]$calls.Add(@{ Arguments = @($args); Environment = $env:UV_PROJECT_ENVIRONMENT; Requirements = @($input) })
            Set-Variable -Name LASTEXITCODE -Value $exitCodes[$args[0]] -Scope 1
        }

        function New-CublasFixture {
            New-Item -ItemType Directory -Path $lib -Force | Out-Null
            foreach ($name in $dlls) {
                Set-Content -LiteralPath "$lib\$name" -Value 'test fixture' -NoNewline
            }
        }

        function Get-BasaltVersion([object[]] $assets) {
            $page = @{ assets = $assets } | ConvertTo-Json -Depth 4
            $urls = json_path $page $manifest.checkver.jsonpath $null $false $false
            $check = $manifest.checkver
            [regex]::Match("$urls", $check.regex).Value -creplace $check.regex, $check.replace
        }

        $prefix = 'https://github.com/jesdga95/basalt/releases/download'
        $x64 = @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/basalt-v1.12.3-windows-x64.zip" }
        $arm = @{ state = 'uploaded'; browser_download_url = "$prefix/v1.12.3/basalt-v1.12.3-windows-arm64.zip" }
    }

    BeforeEach {
        $calls = New-Object System.Collections.ArrayList
        $exitCodes = @{ sync = 0; pip = 0 }
        $architecture = '64bit'
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString())
        $dir = "$root\app with spaces"
        $persist_dir = "$root\persist with spaces"
        $venv = "$persist_dir\.venv"
        $lib = "$venv\Lib\site-packages\nvidia\cu13\bin\x86_64"
        $dlls = 'cublas64_13.dll', 'cublasLt64_13.dll'
        New-Item -ItemType Directory -Path "$dir\bin" | Out-Null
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

    It 'exposes the four native commands and keeps the private environment off PATH' {
        $manifest.version | Should Match '^\d+\.\d+\.\d+\+scoop\.1$'
        $manifest.homepage | Should Be 'https://github.com/jesdga95/basalt'
        $manifest.license | Should Be 'MIT'
        ($manifest.architecture.PSObject.Properties.Name | Sort-Object) -join ',' | Should Be '64bit,arm64'
        $manifest.bin -join ',' | Should Be 'bin\basalt.exe,bin\basalt-bench.exe,bin\basalt-device.exe,bin\basalt-vision.exe'
        $manifest.depends | Should Be 'main/uv'
        ($manifest.persist | Sort-Object) -join ',' | Should Be '.venv,user-data'
        $manifest.env_add_path | Should BeNullOrEmpty
        $manifest.env_set | Should BeNullOrEmpty
        $manifest.post_install | Should BeNullOrEmpty
        $manifest.notes -join ' ' | Should Match 'x64.*cuBLAS.*13\.0\.2\.14'
        $manifest.notes -join ' ' | Should Match 'ARM64.*cuBLAS.*PATH'
        $manifest.notes -join ' ' | Should Not Match 'CUDA libraries are not downloaded'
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
        $upstream = $manifest.version.Split('+')[0]
        $folder = "basalt-v$upstream-windows-$cpu"
        $release.url | Should Be "$prefix/v$upstream/$folder.zip"
        $release.extract_dir | Should Be $folder
        $release.hash | Should Match '^[a-f0-9]{64}$'
        $vars = Get-VersionSubstitution '2.3.4+scoop.1' @{}
        $update.url.Replace('$matchHead', $vars['$matchHead']) | Should Be "$prefix/v2.3.4/basalt-v2.3.4-windows-$cpu.zip"
        $update.extract_dir.Replace('$matchHead', $vars['$matchHead']) | Should Be "basalt-v2.3.4-windows-$cpu"
        $hash = arch_specific 'hash' $manifest.autoupdate $arch
        $hash.url.Replace('$matchHead', $vars['$matchHead']) | Should Be 'https://api.github.com/repos/jesdga95/basalt/releases/tags/v2.3.4'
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
        Get-BasaltVersion @($x64, $other, $arm) | Should Be '1.12.3+scoop.1'
        Get-BasaltVersion @($arm, $x64) | Should Be '1.12.3+scoop.1'
        Compare-Version '0.12.0' '0.12.0+scoop.1' | Should Be 1
        Compare-Version '0.12.0+scoop.1' '0.12.1+scoop.1' | Should Be 1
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

    It 'syncs the persistent environment and seeds the upstream example without models' {
        $architecture = 'arm64'
        & $HookPath
        $calls.Count | Should Be 1
        $calls[0].Arguments -join '|' | Should Be "sync|--locked|--inexact|--no-active|--directory|$dir"
        $calls[0].Environment | Should Be $venv
        @(Get-ChildItem -LiteralPath "$dir\bin").Count | Should Be 0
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

    It 'installs the pinned x64 wheel and hard-links exactly two libraries next to the executable' {
        New-CublasFixture
        Set-Content -LiteralPath "$lib\nvblas64_13.dll" -Value 'unused'
        $pathBefore = $env:PATH
        & $HookPath
        $calls.Count | Should Be 2
        $calls[0].Environment | Should Be $venv
        $calls[1].Arguments -join '|' | Should Be "pip|install|--python|$venv\Scripts\python.exe|--no-deps|--only-binary|:all:|--require-hashes|-r|-"
        $calls[1].Requirements -join '' | Should Be 'nvidia-cublas==13.0.2.14 --hash=sha256:5f7a90456b1392db60e28719547ba6e00696bfa81304b6887cf287f9edf2c1d7'
        $env:PATH | Should Be $pathBefore
        $env:UV_PROJECT_ENVIRONMENT | Should Be "$root\unrelated"
        @(Get-ChildItem -LiteralPath "$dir\bin").Count | Should Be 2
        foreach ($name in $dlls) {
            [IO.File]::WriteAllText("$lib\$name", "changed $name")
            Get-Content -Raw -LiteralPath "$dir\bin\$name" | Should Be "changed $name"
            (Get-Item -LiteralPath "$dir\bin\$name").LinkType | Should Be 'HardLink'
        }
    }

    It 'reuses the environment and preserves config, backups, totals and models on update' {
        New-CublasFixture
        New-Item -ItemType Directory -Path "$data\models" | Out-Null
        Set-Content -LiteralPath $config -Value '{"version":2,"custom":true}' -NoNewline
        Set-Content -LiteralPath "$data\basalt_config.prev.json" -Value 'previous' -NoNewline
        Set-Content -LiteralPath "$data\basalt_config.totals.json" -Value 'stats' -NoNewline
        Set-Content -LiteralPath "$data\models\sample.basalt" -Value 'pack' -NoNewline
        $env:UV_PROJECT_ENVIRONMENT = $null
        & $HookPath
        $dir = "$root\next version"
        New-Item -ItemType Directory -Path "$dir\bin" | Out-Null
        & $HookPath
        $calls.Count | Should Be 4
        $calls[2].Environment | Should Be $venv
        foreach ($name in $dlls) {
            (Get-Item -LiteralPath "$dir\bin\$name").LinkType | Should Be 'HardLink'
        }
        $env:UV_PROJECT_ENVIRONMENT | Should BeNullOrEmpty
        Get-Content -Raw -LiteralPath $config | Should Be '{"version":2,"custom":true}'
        Get-Content -Raw -LiteralPath "$data\basalt_config.prev.json" | Should Be 'previous'
        Get-Content -Raw -LiteralPath "$data\basalt_config.totals.json" | Should Be 'stats'
        Get-Content -Raw -LiteralPath "$data\models\sample.basalt" | Should Be 'pack'
    }

    It 'stops on uv failure and restores the original environment' {
        $exitCodes.sync = 7
        { & $HookPath } | Should Throw 'uv sync failed'
        $calls.Count | Should Be 1
        $env:UV_PROJECT_ENVIRONMENT | Should Be "$root\unrelated"
        Test-Path -LiteralPath $data | Should Be $false
    }

    It 'stops if cuBLAS installation fails even when stale DLLs are present' {
        New-CublasFixture
        $exitCodes.pip = 8
        { & $HookPath } | Should Throw 'cuBLAS installation failed'
        $env:UV_PROJECT_ENVIRONMENT | Should Be "$root\unrelated"
        @(Get-ChildItem -LiteralPath "$dir\bin").Count | Should Be 0
    }

    It 'rejects an incomplete wheel before linking either DLL' {
        New-Item -ItemType Directory -Path $lib | Out-Null
        Set-Content -LiteralPath "$lib\cublas64_13.dll" -Value 'only one'
        { & $HookPath } | Should Throw 'cublasLt64_13.dll'
        @(Get-ChildItem -LiteralPath "$dir\bin").Count | Should Be 0
    }

    It 'does not overwrite a library already bundled with Basalt' {
        New-CublasFixture
        Set-Content -LiteralPath "$dir\bin\cublas64_13.dll" -Value 'existing' -NoNewline
        { & $HookPath } | Should Throw
        Get-Content -Raw -LiteralPath "$dir\bin\cublas64_13.dll" | Should Be 'existing'
    }
}
