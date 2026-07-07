# Put domain name in a variable (e.g. $Domain="noteasy.local")
# Copy Paste:

$BaseDN = "CN=Configuration," + (($Domain.Split('.') | ForEach-Object { "DC=$_" }) -join ",")
Add-Type -AssemblyName System.DirectoryServices.Protocols
$li = New-Object System.DirectoryServices.Protocols.LdapDirectoryIdentifier($Domain, 636)
$conn = New-Object System.DirectoryServices.Protocols.LdapConnection($li)
$conn.SessionOptions.SecureSocketLayer = $true
$conn.SessionOptions.VerifyServerCertificate = { $true }
$conn.AuthType = [System.DirectoryServices.Protocols.AuthType]::Negotiate
$conn.Bind()
$req = New-Object System.DirectoryServices.Protocols.SearchRequest($BaseDN, "(objectClass=pKIEnrollmentService)", [System.DirectoryServices.Protocols.SearchScope]::Subtree, [string[]]@("cn","certificateTemplates"))
$resp = $conn.SendRequest($req)
$id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$sids = (@($id.User.Value) + ($id.Groups | ForEach-Object { $_.Value })) | Where-Object { $_ -match '^S-1-5-21-' }
$sidsArg = ($sids | ForEach-Object { $_.Trim() }) -join ","
$conn.Dispose()
foreach ($entry in $resp.Entries) { $ca = $entry.Attributes["cn"][0].ToString().Trim(); $pub = ($entry.Attributes["certificateTemplates"] | ForEach-Object { [System.Text.Encoding]::UTF8.GetString($_).Trim() } | Sort-Object) -join ", "; Write-Host "`n-------------------------------------`n-domain $Domain -ca $ca -published `"$pub`" -sids `"$sidsArg`" ChromePolicies.reg" }
