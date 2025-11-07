# ============================================
# Export Entra ID structure for documentation
# ============================================

$timestamp = (Get-Date).ToString("yyyyMMdd-HHmmss")
$outputDir = "C:\Users\olmid\Desktop\AZ portfolio\Entra-Enterprise-Setup\exports"
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

Write-Host "Exporting Entra data to $outputDir" -ForegroundColor Cyan

# Export all groups with display name, ID, description
$groups = Get-MgGroup -All | Select-Object DisplayName, Id, Description
$groups | Export-Csv "$outputDir\Groups_$timestamp.csv" -NoTypeInformation
Write-Host "Exported groups ($($groups.Count))"

# Export group membership (each user with their group)
$groupMemberships = foreach ($g in $groups) {
    try {
        $members = Get-MgGroupMember -GroupId $g.Id -All -ErrorAction Stop
        foreach ($m in $members) {
            [PSCustomObject]@{
                GroupName = $g.DisplayName
                GroupId   = $g.Id
                MemberDisplayName = $m.DisplayName
                MemberId = $m.Id
                UserPrincipalName = $m.UserPrincipalName
            }
        }
    } catch {
        Write-Warning "Skipping group $($g.DisplayName): $($_.Exception.Message)"
    }
}
$groupMemberships | Export-Csv "$outputDir\GroupMembers_$timestamp.csv" -NoTypeInformation
Write-Host "Exported group memberships ($($groupMemberships.Count))"

# Export role assignments (Principal → Role)
$roleAssignments = Get-MgRoleManagementDirectoryRoleAssignment -All
$roleAssignments | Select-Object PrincipalId, RoleDefinitionId | 
    Export-Csv "$outputDir\RoleAssignments_$timestamp.csv" -NoTypeInformation
Write-Host "Exported raw role assignments ($($roleAssignments.Count))"

# Cross-reference role names and group names
$roles = Get-MgRoleManagementDirectoryRoleDefinition -All | 
         Select-Object Id, DisplayName

$finalRoles = foreach ($r in $roleAssignments) {
    $roleName = ($roles | Where-Object { $_.Id -eq $r.RoleDefinitionId }).DisplayName
    $groupName = ($groups | Where-Object { $_.Id -eq $r.PrincipalId }).DisplayName
    [PSCustomObject]@{
        GroupName = $groupName
        GroupId   = $r.PrincipalId
        RoleName  = $roleName
        RoleId    = $r.RoleDefinitionId
    }
}
$finalRoles | Export-Csv "$outputDir\ResolvedRoleAssignments_$timestamp.csv" -NoTypeInformation
Write-Host "Exported resolved role assignments ($($finalRoles.Count))"

Write-Host "Export complete! All data saved to: $outputDir" -ForegroundColor Green
