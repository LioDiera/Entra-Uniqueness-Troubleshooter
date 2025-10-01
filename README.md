# Find User by Phone Number

PowerShell script to troubleshoot SMS sign-in uniqueness issues in Entra ID (Azure AD). When you encounter errors enabling SMS sign-in for a user because another user already has that phone number enabled for SMS sign-in, this script helps you find who has it.

## Use Case

When enabling SMS sign-in for a phone number, you may get an error if another user already has that number registered for SMS sign-in. This script helps you:
- Find which user currently has the phone number registered
- Check if SMS sign-in is enabled for that number
- Identify duplicate phone numbers across users
- Resolve uniqueness conflicts before enabling SMS sign-in

## Features

- Phone number normalization for flexible matching
- Search through Mobile, Office, and Alternate Mobile phone numbers
- Filter by SMS sign-in status to find conflicts
- Optional CSV export for documentation
- Progress reporting for large tenants
- Clean table output

## Prerequisites

**PowerShell Modules:**
```powershell
Install-Module Microsoft.Graph.Authentication
Install-Module Microsoft.Graph.Users
Install-Module Microsoft.Graph.Identity.SignIns
```

**Required Permissions:**
- `User.Read.All`
- `UserAuthenticationMethod.Read.All`

## Usage

**Find who has a phone number (typical troubleshooting scenario):**
```powershell
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567"
```

**Find who has SMS sign-in enabled for a number:**
```powershell
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -SmsSignInOnly
```

**Additional options:**
```powershell
# Include disabled users (they may still hold the phone number)
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -IncludeDisabled

# Export results to CSV for documentation
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -ExportToCsv

# Combine options to find all users (including disabled) with SMS sign-in enabled
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -IncludeDisabled -SmsSignInOnly -ExportToCsv
```

**Supported phone number formats:**
- `+1 555-123-4567`
- `555-123-4567`
- `5551234567`
- `+44 20 7946 0958`
- `(555) 123-4567`

## Output

Results are displayed in a table format:

```
Display Name  UPN                      Phone Number     Phone Type  SMS Sign-In         Account Status
------------  ---                      ------------     ----------  -----------         --------------
John Doe      john.doe@contoso.com     +1 555-123-4567  Mobile      notAllowedByPolicy  Enabled
```

## Troubleshooting

**Module errors:** Run the install commands above

**Permission errors:** Ensure you have Global Reader or equivalent permissions

**No results:** 
- Try different phone number formats (with/without country code, spaces, dashes)
- Use `-IncludeDisabled` - a disabled account may still hold the phone number

**SMS sign-in conflict:** If you find a user with SMS sign-in enabled for the number, you'll need to:
1. Remove SMS sign-in from the existing user
2. Or remove the phone number from the existing user
3. Then enable SMS sign-in for the intended user

**Performance:** Large tenants (>10,000 users) may take several minutes

## License

This project is provided as-is for educational and administrative purposes.