#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Users, Microsoft.Graph.Identity.SignIns

<#
.SYNOPSIS
    Finds which Entra ID user has a specific phone number registered as an authentication method.

.DESCRIPTION
    This script searches through all users in your Entra ID tenant to find which user has a specific 
    phone number registered as an authentication method (mobile, office, or alternateMobile).
    
    The script requires the Microsoft Graph PowerShell modules and appropriate permissions.

.PARAMETER PhoneNumber
    The phone number to search for. Can be in any format (e.g., "+1 555-123-4567", "5551234567", etc.)
    The script performs normalized comparison to match various phone number formats.

.PARAMETER IncludeDisabled
    If specified, also searches through disabled user accounts.

.PARAMETER SmsSignInOnly
    If specified, only returns users with SMS sign-in enabled.

.PARAMETER ExportToCsv
    If specified, exports the search results to a CSV file.

.EXAMPLE
    .\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567"
    
    Searches for the phone number "+1 555-123-4567" across all enabled users.

.EXAMPLE
    .\Find-UserByPhoneNumber.ps1 -PhoneNumber "5551234567" -IncludeDisabled
    
    Searches for the phone number "5551234567" across all users including disabled accounts.

.EXAMPLE
    .\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -ExportToCsv
    
    Searches for the phone number and exports results to a CSV file.

.EXAMPLE
    .\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -SmsSignInOnly
    
    Searches for the phone number and only returns users with SMS sign-in enabled.

.NOTES
    Author: GitHub Copilot
    Version: 1.0
    
    Required Permissions:
    - User.Read.All (to read user information)
    - UserAuthenticationMethod.Read.All (to read authentication methods)
    
    Required Modules:
    - Microsoft.Graph.Authentication
    - Microsoft.Graph.Users  
    - Microsoft.Graph.Identity.SignIns
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true, HelpMessage = "Enter the phone number to search for")]
    [string]$PhoneNumber,
    
    [Parameter(Mandatory = $false, HelpMessage = "Include disabled user accounts in search")]
    [switch]$IncludeDisabled,
    
    [Parameter(Mandatory = $false, HelpMessage = "Show only users with SMS sign-in enabled")]
    [switch]$SmsSignInOnly,
    
    [Parameter(Mandatory = $false, HelpMessage = "Export results to CSV file")]
    [switch]$ExportToCsv
)

# Function to normalize phone numbers for comparison
function Normalize-PhoneNumber {
    param([string]$Phone)
    
    if ([string]::IsNullOrWhiteSpace($Phone)) {
        return ""
    }
    
    # Remove all non-digit characters except +
    $normalized = $Phone -replace '[^\d+]', ''
    
    # If it starts with +, keep it, otherwise just digits
    if ($normalized.StartsWith('+')) {
        return $normalized
    } else {
        return $normalized
    }
}

# Function to check if phone numbers match
function Test-PhoneNumberMatch {
    param(
        [string]$SearchNumber,
        [string]$UserNumber
    )
    
    if ([string]::IsNullOrWhiteSpace($UserNumber)) {
        return $false
    }
    
    $normalizedSearch = Normalize-PhoneNumber $SearchNumber
    $normalizedUser = Normalize-PhoneNumber $UserNumber
    return $normalizedSearch -eq $normalizedUser
}

# Function to get phone type description
function Get-PhoneTypeDescription {
    param([string]$PhoneTypeId)
    
    switch ($PhoneTypeId) {
        "b6332ec1-7057-4abe-9331-3d72feddfe41" { return "Alternate Mobile" }
        "e37fc753-ff3b-4958-9484-eaa9425c82bc" { return "Office" }
        "3179e48a-750b-4051-897c-87b9720928f7" { return "Mobile" }
        default { return "Unknown ($PhoneTypeId)" }
    }
}

try {
    Write-Host "Searching for phone number: $PhoneNumber" -ForegroundColor Cyan
    Write-Host "Configuration:" -ForegroundColor Yellow
    Write-Host "   - Include Disabled: $IncludeDisabled" -ForegroundColor Gray
    Write-Host "   - SMS Sign-In Only: $SmsSignInOnly" -ForegroundColor Gray
    Write-Host "   - Export to CSV: $ExportToCsv" -ForegroundColor Gray
    Write-Host ""

    # Check if already connected to Microsoft Graph
    $context = Get-MgContext
    if (-not $context) {
        Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Yellow
        Connect-MgGraph -Scopes "User.Read.All", "UserAuthenticationMethod.Read.All" -NoWelcome
        Write-Host "Connected successfully!" -ForegroundColor Green
    } else {
        Write-Host "Already connected to Microsoft Graph" -ForegroundColor Green
        Write-Host "   Tenant: $($context.TenantId)" -ForegroundColor Gray
        Write-Host "   Account: $($context.Account)" -ForegroundColor Gray
    }
    Write-Host ""

    # Get all users
    Write-Host "Retrieving users from Entra ID..." -ForegroundColor Yellow
    
    $userFilter = if ($IncludeDisabled) { $null } else { "accountEnabled eq true" }
    $users = Get-MgUser -All -Filter $userFilter -Property Id, DisplayName, UserPrincipalName, AccountEnabled
    
    Write-Host "   Found $($users.Count) users to search" -ForegroundColor Gray
    Write-Host ""

    # Search results
    $matchingUsers = @()
    $processedCount = 0
    $totalUsers = $users.Count

    Write-Host "Searching through user authentication methods..." -ForegroundColor Yellow
    
    foreach ($user in $users) {
        $processedCount++
        
        # Show progress
        if ($processedCount % 50 -eq 0 -or $processedCount -eq $totalUsers) {
            $percentComplete = [math]::Round(($processedCount / $totalUsers) * 100, 1)
            Write-Progress -Activity "Searching users" -Status "Processing $processedCount of $totalUsers users ($percentComplete%)" -PercentComplete $percentComplete
        }

        try {
            # Get phone authentication methods directly for this user
            $phoneAuthMethods = Get-MgUserAuthenticationPhoneMethod -UserId $user.Id -ErrorAction SilentlyContinue
            
            if ($phoneAuthMethods) {
                foreach ($phoneMethod in $phoneAuthMethods) {
                    if ($phoneMethod -and (Test-PhoneNumberMatch $PhoneNumber $phoneMethod.PhoneNumber)) {
                        # Apply SMS sign-in filter if requested
                        if ($SmsSignInOnly -and $phoneMethod.SmsSignInState -ne 'ready') {
                            continue
                        }
                        
                        $matchingUser = [PSCustomObject]@{
                            DisplayName = $user.DisplayName
                            UserPrincipalName = $user.UserPrincipalName
                            UserId = $user.Id
                            PhoneNumber = $phoneMethod.PhoneNumber
                            PhoneType = $phoneMethod.PhoneType
                            PhoneTypeDescription = Get-PhoneTypeDescription $phoneMethod.Id
                            SmsSignInState = $phoneMethod.SmsSignInState
                            AccountEnabled = $user.AccountEnabled
                        }
                        $matchingUsers += $matchingUser
                    }
                }
            }
        }
        catch {
            # Skip this user if we can't read their authentication methods
            Write-Verbose "Could not read authentication methods for user: $($user.UserPrincipalName)"
            continue
        }
    }

    # Clear progress bar
    Write-Progress -Activity "Searching users" -Completed

    Write-Host ""
    Write-Host "Search Results:" -ForegroundColor Cyan

    if ($matchingUsers.Count -eq 0) {
        Write-Host "   No users found with phone number: $PhoneNumber" -ForegroundColor Red
        Write-Host ""
        Write-Host "Suggestions:" -ForegroundColor Yellow
        Write-Host "   - Try different phone number formats" -ForegroundColor Gray
        Write-Host "   - Use -IncludeDisabled to search disabled accounts" -ForegroundColor Gray
        Write-Host "   - Remove -SmsSignInOnly filter if currently applied" -ForegroundColor Gray
    } else {
        Write-Host "   Found $($matchingUsers.Count) matching user(s):" -ForegroundColor Green
        Write-Host ""
        
        # Display results in table format
        $matchingUsers | Format-Table -AutoSize -Property @(
            @{Label="Display Name"; Expression={$_.DisplayName}},
            @{Label="UPN"; Expression={$_.UserPrincipalName}},
            @{Label="Phone Number"; Expression={$_.PhoneNumber}},
            @{Label="Phone Type"; Expression={$_.PhoneTypeDescription}},
            @{Label="SMS Sign-In"; Expression={$_.SmsSignInState}},
            @{Label="Account Status"; Expression={if ($_.AccountEnabled) { 'Enabled' } else { 'Disabled' }}}
        )
        
        # Export to CSV if requested
        if ($ExportToCsv) {
            $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
            $csvPath = "PhoneNumberSearchResults_$timestamp.csv"
            $matchingUsers | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
            Write-Host "Results exported to: $csvPath" -ForegroundColor Green
            Write-Host ""
        }
    }

} catch {
    Write-Error "An error occurred: $($_.Exception.Message)"
    Write-Host ""
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "   - Ensure you have the required PowerShell modules installed:" -ForegroundColor Gray
    Write-Host "     Install-Module Microsoft.Graph.Authentication" -ForegroundColor Gray
    Write-Host "     Install-Module Microsoft.Graph.Users" -ForegroundColor Gray
    Write-Host "     Install-Module Microsoft.Graph.Identity.SignIns" -ForegroundColor Gray
    Write-Host "   - Verify you have the required permissions:" -ForegroundColor Gray
    Write-Host "     User.Read.All, UserAuthenticationMethod.Read.All" -ForegroundColor Gray
    Write-Host "   - Check your internet connection and Graph API availability" -ForegroundColor Gray
} finally {
    Write-Host "Search completed at $(Get-Date)" -ForegroundColor Cyan
}