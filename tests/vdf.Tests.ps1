param(
    [string] $ScoopPath = "$env:USERPROFILE/scoop/apps/scoop/current"
)

Describe 'Video Duplicate Finder rolling release' {
    BeforeAll {
        . "$ScoopPath/lib/json.ps1"
        . "$ScoopPath/lib/versions.ps1"
        . "$ScoopPath/lib/autoupdate.ps1"
        Add-Type -Path "$ScoopPath/supporting/validator/bin/Scoop.Validator.dll"
        $manifestPath = "$PSScriptRoot/../bucket/vdf.json"
        $manifest = Get-Content -LiteralPath $manifestPath -Raw -ErrorAction Stop | ConvertFrom-Json

        function Get-VdfVersion([string] $page) {
            $check = $manifest.checkver
            $timestamp = json_path $page $check.jsonpath $null $false $false
            [regex]::Match("$timestamp", $check.regex).Value -creplace $check.regex, $check.replace
        }
    }

    It 'validates against the installed Scoop schema' {
        $validator = New-Object Scoop.Validator("$ScoopPath/schema.json", $true)
        $validator.Validate($manifestPath) | Should Be $true
        $validator.Errors.Count | Should Be 0
    }

    It 'tracks the rolling Windows GUI zip with a timestamp and SHA-256' {
        $manifest.version | Should Match '^\d{4}\.\d{2}\.\d{2}\.\d{6}$'
        $manifest.hash | Should Match '^[a-f0-9]{64}$'
        $manifest.url | Should Be 'https://github.com/0x90d/videoduplicatefinder/releases/download/4.1.x/GUI-win-x64.zip'
        $manifest.autoupdate.url | Should Be $manifest.url
        $manifest.checkver.url | Should Be 'https://api.github.com/repos/0x90d/videoduplicatefinder/releases/tags/4.1.x'
        $manifest.autoupdate.hash.url | Should Be $manifest.checkver.url
    }

    It 'orders same-day rebuilds to the second after the old date-only version' {
        $page = '{"assets":[{"name":"GUI-win-x64.zip","state":"uploaded","updated_at":"2026-12-23T07:57:00Z"}]}'
        $first = Get-VdfVersion $page
        $second = Get-VdfVersion $page.Replace('07:57:00', '07:57:01')
        $first | Should Be '2026.12.23.075700'
        $second | Should Be '2026.12.23.075701'
        Compare-Version '2026.12.23' $first | Should Be 1
        Compare-Version $first $second | Should Be 1
    }

    It 'reads the time and digest of the same GUI asset regardless of field order' {
        $page = @{ assets = @(
            @{ name = 'CLI-win-x64.zip'; state = 'uploaded'; updated_at = '2026-12-24T11:00:00Z'; digest = 'sha256:' + ('a' * 64) }
            [ordered]@{ updated_at = '2026-12-24T00:00:00Z'; state = 'uploaded'; digest = 'sha256:' + ('b' * 64); name = 'GUI-win-x64.zip' }
        ) } | ConvertTo-Json -Depth 4
        Get-VdfVersion $page | Should Be '2026.12.24.000000'
        $path = $manifest.autoupdate.hash.jsonpath.Replace('$basename', 'GUI-win-x64.zip')
        format_hash (json_path $page $path $null $false $false) | Should Be ('b' * 64)
    }

    It 'ignores <case>' -TestCases @(
        @{ case = 'missing assets'; page = '{"assets":[]}' }
        @{ case = 'a similarly named file'; page = '{"assets":[{"name":"GUI-win-x64.zip.sha256","state":"uploaded","updated_at":"2026-12-23T07:57:00Z"}]}' }
        @{ case = 'an unfinished upload'; page = '{"assets":[{"name":"GUI-win-x64.zip","state":"starter","updated_at":"2026-12-23T07:57:00Z"}]}' }
        @{ case = 'a date without a time'; page = '{"assets":[{"name":"GUI-win-x64.zip","state":"uploaded","updated_at":"2026-12-23"}]}' }
    ) {
        param($case, $page)
        Get-VdfVersion $page | Should BeNullOrEmpty
    }
}
