# Put domain name in a variable (e.g. $Domain="noteasy.local")
# Copy Paste:

$BaseDN = "CN=Configuration," + (($Domain.Split('.') | ForEach-Object { "DC=$_" }) -join ",")
$de = [System.DirectoryServices.DirectoryEntry]::new("LDAP://${Domain}:389/$BaseDN")
$ds = [System.DirectoryServices.DirectorySearcher]::new($de)
$ds.Filter = "(objectClass=pKIEnrollmentService)";
$ds.SearchScope = [System.DirectoryServices.SearchScope]::Subtree
[void]$ds.PropertiesToLoad.Add("cn")
[void]$ds.PropertiesToLoad.Add("certificateTemplates")
$id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$sids = (@($id.User.Value) + ($id.Groups | ForEach-Object { $_.Value })) | Where-Object { $_ -match '^S-1-5-21-' }
$sidsArg = ($sids | ForEach-Object { $_.Trim() }) -join ","
foreach ($r in $ds.FindAll()) { $ca = $r.Properties["cn"][0].Trim()
$pub = ($r.Properties["certificateTemplates"] | ForEach-Object { $_.Trim() } | Sort-Object) -join ", "
Write-Host "`n-------------------------------------`n-domain $Domain -ca $ca -published `"$pub`" -sids `"$sidsArg`" ChromePolicies.reg" }