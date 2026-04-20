Describe 'Module manifest' {

    BeforeAll {
        $script:manifestPath = Join-Path $PSScriptRoot '..\..\src\AzureLocal.Day2Operations.psd1' | Resolve-Path
    }

    It 'is a valid PowerShell module manifest' {
        { Test-ModuleManifest $script:manifestPath -ErrorAction Stop } | Should -Not -Throw
    }

    It 'declares M0 version 0.0.1' {
        $m = Test-ModuleManifest $script:manifestPath
        $m.Version.ToString() | Should -Be '0.0.1'
    }

    It 'targets PowerShell 5.1 minimum' {
        $m = Test-ModuleManifest $script:manifestPath
        $m.PowerShellVersion | Should -Be '5.1'
    }

    It 'declares the MIT license URI' {
        $m = Test-ModuleManifest $script:manifestPath
        $m.LicenseUri | Should -Match 'LICENSE'
    }
}

Describe 'Module loader' {

    BeforeAll {
        $script:psd1 = Join-Path $PSScriptRoot '..\..\src\AzureLocal.Day2Operations.psd1' | Resolve-Path
    }

    It 'imports without error' {
        { Import-Module $script:psd1 -Force -ErrorAction Stop } | Should -Not -Throw
    }

    It 'exports zero functions in M0 (no public cmdlets implemented yet)' {
        Import-Module $script:psd1 -Force
        $exported = (Get-Module AzureLocal.Day2Operations).ExportedFunctions.Keys
        $exported.Count | Should -Be 0
    }

    AfterAll {
        Remove-Module AzureLocal.Day2Operations -ErrorAction SilentlyContinue
    }
}
