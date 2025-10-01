# Find User by Phone Number Scripts

This repository contains PowerShell scripts to find which Entra ID (Azure AD) us   Account Status: Enabled
```

## 📄 CSV Export

You can optionally export search results to a CSV file by using the `-ExportToCsv` switch:

```powershell
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -ExportToCsv
```

This will create a file named `PhoneNumberSearchResults_YYYYMMDD_HHMMSS.csv` with all matching results.

## 🔧 Troubleshootingas a specific phone number registered as an authentication method.

## 📋 Scripts

### 1. `Find-UserByPhoneNumber.ps1` (Full-Featured)
Advanced script with comprehensive features:
- ✅ Detailed progress reporting with percentage complete
- ✅ Include disabled users option
- ✅ Filter by SMS sign-in status
- ✅ Phone number normalization for flexible matching
- ✅ Comprehensive error handling
- ✅ Optional CSV export
- ✅ Colored output for better readability
- ✅ Phone type identification (Mobile, Office, Alternate Mobile)

### 2. `Find-UserByPhone-Simple.ps1` (Basic Version)
Streamlined version for quick searches:
- ✅ Basic phone number search functionality
- ✅ Minimal dependencies
- ✅ Quick and easy to use

## 🚀 Prerequisites

### PowerShell Modules
Install the required Microsoft Graph PowerShell modules:

```powershell
Install-Module Microsoft.Graph.Authentication
Install-Module Microsoft.Graph.Users
Install-Module Microsoft.Graph.Identity.SignIns
```

### Permissions
You need the following Microsoft Graph API permissions:
- `User.Read.All` - To read user information
- `UserAuthenticationMethod.Read.All` - To read authentication methods

## 📖 Usage

### Full-Featured Script

```powershell
# Basic search (enabled users only)
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567"

# Include disabled users in search
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -IncludeDisabled

# Show only users with SMS sign-in enabled
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -SmsSignInOnly

# Export results to CSV
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -ExportToCsv

# Combine options
.\Find-UserByPhoneNumber.ps1 -PhoneNumber "+1 555-123-4567" -IncludeDisabled -SmsSignInOnly -ExportToCsv
```

### Simple Script

```powershell
.\Find-UserByPhone-Simple.ps1 -PhoneNumber "+1 555-123-4567"
```

## 📱 Supported Phone Number Formats

The scripts can handle various phone number formats:
- `+1 555-123-4567`
- `555-123-4567`
- `5551234567`
- `+44 20 7946 0958`
- `(555) 123-4567`

## 🔍 What Gets Searched

The scripts search through all registered authentication methods and find phone numbers registered as:
- **Mobile** phone numbers
- **Office** phone numbers
- **Alternate Mobile** phone numbers

## 📊 Output Information

When a match is found, you'll see:
- User's Display Name
- User Principal Name (UPN)
- User ID (GUID)
- The matching phone number
- Phone type (Mobile, Office, Alternate Mobile)
- SMS sign-in status
- Account status (Enabled/Disabled)

## 🎯 Example Output

```
Searching for phone number: +1 555-123-4567
Configuration:
   - Include Disabled: False
   - SMS Sign-In Only: False
   - Export to CSV: False

Already connected to Microsoft Graph
   Tenant: 12345678-1234-1234-1234-123456789012
   Account: admin@contoso.com

Retrieving users from Entra ID...
   Found 1,250 users to search

Searching through user authentication methods...

Search Results:
   Found 1 matching user(s):

Display Name  UPN                      Phone Number     Phone Type       SMS Sign-In         Account Status
------------  ---                      ------------     ----------       -----------         --------------
John Doe      john.doe@contoso.com     +1 555-123-4567  Mobile           notAllowedByPolicy  Enabled
```

##  Troubleshooting

### Common Issues

1. **Module not found errors**
   ```powershell
   Install-Module Microsoft.Graph.Authentication
   Install-Module Microsoft.Graph.Users
   Install-Module Microsoft.Graph.Identity.SignIns
   ```

2. **Permission errors**
   - Ensure you have Global Reader or equivalent permissions
   - Contact your Entra ID administrator to grant required permissions

3. **Connection issues**
   - Check internet connectivity
   - Verify Microsoft Graph API availability
   - Try disconnecting and reconnecting: `Disconnect-MgGraph` then run the script again

### Performance Notes

- Large tenants (>10,000 users) may take several minutes to complete
- The script shows progress updates every 50 users processed
- Consider running during off-peak hours for large environments

## 📝 License

This project is provided as-is for educational and administrative purposes.

## 🤝 Contributing

Feel free to submit issues, fork the repository, and create pull requests for any improvements.