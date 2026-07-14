# CertSnitch

Generates a ready-to-paste `certipy parse -format reg` command by querying AD CS over LDAP - no RSAT, no AD module, no disk artifacts.

Uses raw .NET `DirectoryServices` so it blends in with normal application traffic.

## Usage

1. Open `regedit` and export `Computer\HKEY_USERS\.DEFAULT\Software\Microsoft\Cryptography\CertificateTemplateCache` - save the `.reg` file as `ChromePolicies.reg`

2. Set your domain variable, then copy paste CertSnitch/CertSnitch-Ldaps content into the PowerShell session:

```powershell
$Domain = "corp.local"
```

**CertSnitch.ps1** - plain LDAP (port 389)

**CertSnitch-Ldaps.ps1** - LDAPS (port 636), bypasses self-signed cert validation

3. Run the `certipy parse` command printed by the script:

```
certipy parse -format reg <certipy output from CertSnitch>
```

## Output

Prints the full `certipy parse` command with CA name, published templates, and current user token SIDs pre-filled.

## Notes

CA web enrollment information is not gathered by this method - ESC8 cannot be assessed through this approach.
