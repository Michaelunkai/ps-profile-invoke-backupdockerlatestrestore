$__extractedFunctionName = 'Invoke-BackupDockerLatestRestore'
$__extractedCommandName = 'Invoke-BackupDockerLatestRestore'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function Invoke-BackupDockerLatestRestore {
    [CmdletBinding(DefaultParameterSetName = 'Path')]
    param(
        [Parameter(Mandatory, Position = 0, ParameterSetName = 'Path')]
        [string]$Path,

        [Parameter(Mandatory, Position = 0, ParameterSetName = 'Name')]
        [string]$Name,

        [string]$DestinationPath
    )

    Initialize-BackupDockerEnvironment

    $repoSlug = $null
    $projectPath = $null
    try {
        if ($PSCmdlet.ParameterSetName -eq 'Path') {
            $projectPath = Resolve-BackupDockerProjectPath -Path $Path
            $repoSlug = Get-BackupDockerRepoSlug -Path $projectPath
        } else {
            $repoSlug = Get-BackupDockerRepoSlugFromReference -Reference $Name
            $projectPath = Resolve-BackupDockerSourcePathFromRepoSlug -RepoSlug $repoSlug
        }
    } catch {
        Write-Error $_.Exception.Message
        return $null
    }

    $repository = Get-BackupDockerRepositoryFromSlug -RepoSlug $repoSlug
    $latestTag = Get-BackupDockerLatestRemoteTag -RepoSlug $repoSlug
    $imageRef = "${repository}:$latestTag"
    $targetPath = if ($DestinationPath) {
        [System.IO.Path]::GetFullPath($DestinationPath)
    } else {
        $projectPath
    }

    $restoreResult = Invoke-BackupDockerImageRestore -ImageRef $imageRef -SourcePath $projectPath -DestinationPath $targetPath
    [pscustomobject]@{
        ProjectPath = $projectPath
        DestinationPath = $restoreResult.DestinationPath
        Repository = $repository
        Tag = $latestTag
        ImageRef = $imageRef
        DockerTargetPath = $restoreResult.DockerTargetPath
    }
}

& $__extractedCommandName @__extractedArgs