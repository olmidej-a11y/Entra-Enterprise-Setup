# --- Load Graph modules ---
Import-Module Microsoft.Graph.Users
Import-Module Microsoft.Graph.Groups

# --- Connect to Microsoft Graph ---
Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "Directory.ReadWrite.All", "RoleManagement.ReadWrite.Directory"

# --- File paths ---
$UserCSVPath = "C:\Users\olmid\Desktop\AZ portfolio\Entra-Enterprise-Setup\scripts\LayiCorp-Users.csv"
$RoleAssignmentCSVPath = "C:\Users\olmid\Desktop\AZ portfolio\Entra-Enterprise-Setup\scripts\Role_Assignment_Input.csv"
$OutputPath = "C:\Users\olmid\Desktop\AZ portfolio\Entra-Enterprise-Setup\exports\OutputLog.txt"

# --- Read CSV files ---
$Users = Import-Csv -Path $UserCSVPath
$RoleAssignments = Import-Csv -Path $RoleAssignmentCSVPath

# --- Initialize log file ---
"" | Out-File -FilePath $OutputPath

# --- Logging function ---
function Log {
    param([string]$Message)
    $Message | Out-File -FilePath $OutputPath -Append
    Write-Host $Message
}

# --- Create groups ---
$Groups = @{}
foreach ($assignment in ($RoleAssignments | Select-Object -Unique GroupName, GroupId, Department)) {
    $GroupName = $assignment.GroupName
    $Description = "Group for $($assignment.Department)"

    try {
        # Check if group already exists
        $ExistingGroup = Get-MgGroup -Filter "displayName eq '$GroupName'" -ErrorAction SilentlyContinue
        if ($ExistingGroup) {
            Log "[INFO] Group already exists: $GroupName"
            $Groups[$GroupName] = $ExistingGroup
        } else {
            $NewGroup = New-MgGroup -DisplayName $GroupName `
                -MailEnabled:$false `
                -MailNickname ($GroupName -replace "[^a-zA-Z0-9]", "") `
                -SecurityEnabled:$true `
                -Description $Description `
                -IsAssignableToRole:$true -ErrorAction Stop

            Log "[+] Created group: $GroupName"
            $Groups[$GroupName] = $NewGroup
        }
    } catch {
        Log "[WARN] Failed to create group ${GroupName}: $($_.Exception.Message)"
    }
}

# --- Create users and assign to groups ---
foreach ($user in $Users) {
    $UserPrincipalName = "$($user.FirstName).$($user.LastName)@olmidejgmail.onmicrosoft.com"

    try {
        # Check if user exists
        $ExistingUser = Get-MgUser -UserId $UserPrincipalName -ErrorAction SilentlyContinue
        if ($ExistingUser) {
            Log "[INFO] User already exists: $UserPrincipalName"
            $NewUser = $ExistingUser
        } else {
            $NewUser = New-MgUser -DisplayName "$($user.FirstName) $($user.LastName)" `
                -UserPrincipalName $UserPrincipalName `
                -MailNickname "$($user.FirstName)$($user.LastName)" `
                -AccountEnabled:$true `
                -PasswordProfile @{ForceChangePasswordNextSignIn = $true; Password = "P@ssword123"} `
                -GivenName $user.FirstName `
                -Surname $user.LastName `
                -JobTitle $user.JobTitle `
                -Department $user.Department -ErrorAction Stop

            Log "[+] Created user: $UserPrincipalName"
        }
    } catch {
        Log "[WARN] Failed to create user ${UserPrincipalName}: $($_.Exception.Message)"
        continue
    }

    # --- Department group assignment ---
    $DeptGroupName = ($RoleAssignments | Where-Object { $_.Department -eq $user.Department -and $_.JobTitle -eq $user.JobTitle }).GroupName
    if ($DeptGroupName -and $Groups.ContainsKey($DeptGroupName)) {
        try {
            # Check if already a member
            $IsMember = Get-MgGroupMember -GroupId $Groups[$DeptGroupName].Id -All:$true | Where-Object { $_.Id -eq $NewUser.Id }
            if (-not $IsMember) {
                New-MgGroupMember -GroupId $Groups[$DeptGroupName].Id -DirectoryObjectId $NewUser.Id -ErrorAction Stop
                Log "[+] Added user $UserPrincipalName to group $DeptGroupName"
            } else {
                Log "[INFO] User $UserPrincipalName already in group $DeptGroupName"
            }
        } catch {
            Log "[WARN] Failed to add user ${UserPrincipalName} to group ${DeptGroupName}: $($_.Exception.Message)"
        }
    }
}

# --- Final log entry ---
Log "Script execution completed. Output saved to: $OutputPath"
