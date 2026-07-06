# CertSnitch

Generates a ready-to-paste `certipy parse -format reg` command by querying AD CS over LDAP - no RSAT, no AD module, no disk artifacts.

Uses raw .NET `DirectoryServices` so it blends in with normal application traffic.

## Usage

Set your domain variable, then paste either ldap/ldaps .txt contents to the PowerShell session:

```powershell
$Domain = "corp.local"
```

**CertSnitch.txt** - plain LDAP (port 389)

**CertSnitch-Ldaps.txt** - LDAPS (port 636), bypasses self-signed cert validation

## Output

Prints the full `certipy parse` command with CA name, published templates, and current user token SIDs pre-filled.
