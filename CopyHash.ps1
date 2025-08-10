# SCRIPT: MainScript.ps1 (Portable Version with Timed Shutdown)
# PURPOSE: Gets the Autopilot hash from a running Windows PC and saves it to the USB drive it is running from.
if ((Get-ExecutionPolicy) -ne 'Bypass' -and (Get-ExecutionPolicy) -ne 'Unrestricted') {
    Write-Host "Relaunching script with -ExecutionPolicy Bypass..."
    Start-Process powershell.exe "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Write-Host "----------------------------------------------------"
Write-Host "Searching for the USB drive..."
Write-Host "----------------------------------------------------"

# The script's own location determines the target drive.
$PSScriptRoot = Split-Path -Parent -Path $MyInvocation.MyCommand.Definition
$TargetVolume = Get-Volume -FilePath $PSScriptRoot

# Check if the volume was successfully found.
if ($TargetVolume) {
    # If found, construct the full root path (e.g., "E:\")
    $DrivePath = $TargetVolume.DriveLetter + ":\"
    Write-Host "Success! Found drive at: $DrivePath"
    Write-Host ""
    
    # Define and create the "Hashes" folder
    $HashFolder = Join-Path -Path $DrivePath -ChildPath "Hashes"
    if (-not (Test-Path -Path $HashFolder)) {
        Write-Host "Creating folder: $HashFolder"
        New-Item -Path $HashFolder -ItemType Directory
    }

    # Define the output file path inside the "Hashes" folder.
    $OutputFile = Join-Path -Path $HashFolder -ChildPath "Autopilot-Hash-$env:computername.csv"
    
    # Define the full path to the hash script
    $HashScript = Join-Path -Path $PSScriptRoot -ChildPath "Get-WindowsAutoPilotInfo.ps1"
    
    Write-Host "Starting Autopilot Hash Capture..."
    Write-Host "Running Get-WindowsAutoPilotInfo script..."
    Write-Host "Saving hash to: $OutputFile"

    # Run the script from its location on the USB drive
    & $HashScript -OutputFile $OutputFile

    Write-Host ""
    Write-Host "Hash capture complete!" -ForegroundColor Green
    
} else {
    # If the drive isn't found, display a clear error message.
    Write-Host "ERROR: Could not determine the drive the script is running from." -ForegroundColor Red
}

# --- Final Action: Timed Shutdown ---
Write-Host "----------------------------------------------------"
Write-Host "Script finished. The computer will shut down in 60 seconds."
shutdown.exe -s -t 60