@{
    Severity     = @('Error','Warning','Information')
    IncludeRules = @('PSAvoidUsingCmdletAliases',
                     'PSAvoidUsingPositionalParameters',
                     'PSAvoidGlobalVars',
                     'PSAvoidUsingInvokeExpression',
                     'PSAvoidUsingPlainTextForPassword',
                     'PSAvoidUsingConvertToSecureStringWithPlainText',
                     'PSUseDeclaredVarsMoreThanAssignments',
                     'PSUseShouldProcessForStateChangingFunctions',
                     'PSUseSingularNouns',
                     'PSUseApprovedVerbs',
                     'PSReservedCmdletChar',
                     'PSReservedParams',
                     'PSPossibleIncorrectComparisonWithNull',
                     'PSAvoidDefaultValueSwitchParameter',
                     'PSAvoidTrailingWhitespace')
    ExcludeRules = @()
    Rules        = @{
        PSUseCompatibleSyntax = @{
            Enable         = $true
            TargetVersions = @('5.1','7.4')
        }
    }
}
