# LayiCorp Entra ID Enterprise Automation

## Overview
This project automates **user provisioning, group management, and Entra ID (Azure AD)** access control using PowerShell and the Microsoft Graph API.

It delivers an **Infrastructure-as-Code (IaC)** approach to identity governance by enabling repeatable, scalable, and auditable provisioning of users and role-based access assignments.

---

## Key Objectives
- Automate **user and group creation** from CSV configuration files.  
- Dynamically assign users to department/jobtitle-based groups.  
- Implement **group-based role assignments** in Entra ID for permission inheritance.  
- Maintain full audit logging and configuration-driven control.  
- Enable **idempotent (re-runnable)** provisioning with zero duplication.

---

## Architecture Overview

### Core Concept
Users belong to **groups**, and groups have **roles** assigned.  
This ensures Entra ID automatically grants permissions through **group membership inheritance**.

[Users] → [Department + JobTitle Group] → [Entra Role] → [Permissions]



Example:

| User | Department | Group | Role |
|-------|-------------|--------|------|
| Alice Johnson | IT_Helpdesk_L1 | LayiCorp-IT_Helpdesk_L1-Helpdesk_Technician_(Junior) | Directory Readers |

---

## File Structure

| File | Purpose |
|------|----------|
| ![CreateUsers.ps1](scripts/CreateUsers.ps1) | Creates users, groups, and assigns users to groups automatically. |
| ![LayiCorp-Users.csv](scripts/LayiCorp-Users.csv) | Defines all users (FirstName, LastName, Department, JobTitle). |
| ![GroupRoleMapping.csv](scripts/GroupRoleMapping.csv)| Maps departments and job titles to Entra roles. |
| ![Role_Assignment_Input.csv](scripts/Role_Assignment_Input.csv) | Defines which groups should receive which Entra roles. |
| ![OutputLog.txt](scripts/OutputLog.txt) | Execution log (tracks creation and membership actions). |
| ![Groups_20251106-175615.csv](exports/Groups_20251106-175615.csv) | Export of all groups created in Entra ID. |
| ![GroupMembers_20251106-175615.csv](exports/GroupMembers_20251106-175615.csv) | Export of all user-to-group membership mappings. |
| ![ResolvedRoleAssignments_20251106-175615.csv](exports/ResolvedRoleAssignments_20251106-175615.csv) | Verified role assignments per group. |
| ![RoleAssignments_20251106-175615.csv](exports/RoleAssignments_20251106-175615.csv) | Raw export of Entra ID role assignments. |


---

## Automation Flow

### 1. Create Users and Groups
**Script:** `CreateUsers.ps1`

- Reads user data from `LayiCorp-Users.csv`
- Dynamically generates groups per department and job title
- Creates new groups if not existing
- Adds users to the appropriate group
- Logs all operations in `OutputLog.txt`



### 2. Assign Entra Roles (Manual Initialization)
Roles were assigned manually once per group:

|Department|Groups |	Role |
|----------|-------|-------|
|IT_Helpdesk_L1 |	LayiCorp-IT_Helpdesk_L1-*|	Helpdesk Administrator |
|IT_Operators_L2 | LayiCorp-IT_Operators_L2-*| User Administrator|
|IT_Security |	LayiCorp-IT_Security-* |	Security Reader / Security Operator / Security Administrator|
|IT_SysAdmins_L3 |	LayiCorp-IT_SysAdmins_L3-* | Groups Administrator|
|HR	 |LayiCorp-HR-* |	HR User Manager|


### Why manual?

Role assignment was performed manually once during setup because Entra’s API restricts automation of certain built-in roles under Free Tier tenants.
After setup, all role inheritance is automatic. Adding a user to a group applies the corresponding permissions instantly.

### 3.Verify Role Assignments
Check  exports:

- ![ResolvedRoleAssignments](exports/ResolvedRoleAssignments_20251106-175615.csv)

- ![RoleAssignments](exports/RoleAssignments_20251106-175615.csv)



---


 ## Visual Architecture Diagram

                 ┌─────────────────────────────────────────┐
                 │              LayiCorp Users             │
                 │     (From LayiCorp-Users.csv)           │
                 └─────────────────────────────────────────┘
                                    │
                                    ▼
            	       ┌────────────────────────────┐
            	       │   Department + JobTitle    │
          	           │  → Dynamic Group Creation  │
           	           │  (CreateUsers.ps1)         │
                       └────────────────────────────┘
                                    │
                                    ▼
               	     ┌───────────────────────────┐
               	     │   Entra Security Groups   │
               	     │     (e.g.zzz-LayiCorp-    |
                     |        IT_Security)       | 
                     └───────────────────────────┘
                                   │
                                   ▼
                     ┌───────────────────────────┐
               	     │ Entra Sub-Security Groups │
               	     │(e.g. LayiCorp-IT_Security)│
                     └───────────────────────────┘
                                   │
                                   ▼
                  ┌────────────────────────────────┐
                  │ Role Assignment per Sub-Group  │
                  │ (Helpdesk Admin, Global Reader)│
                  └────────────────────────────────┘
                                  │
                                  ▼
                  ┌───────────────────────────────┐
                  │   Permissions Inherited by    │
                  │   All Sub-Group Members       │
                  └───────────────────────────────┘

---                  
## Outcome
|Category |	Status|
|---------|-------|
|User Creation |Automated |
|Group Creation |Automated |
|Membership Assignment |Automated |
|Role Assignment |	 Manually Initialized, Automatically Inherited |
|Logging & Documentation |	 Automated |

---

## Logs & Verification
- OutputLog.txt — Trace of user and group creation

- Groups_20251106-175615.csv — List of all Entra groups created

- GroupMembers_20251106-175615.csv — Mapping of users to their assigned groups

- ResolvedRoleAssignments_20251106-175615.csv — Verified role assignments

- RoleAssignments_20251106-175615.csv — Exported Entra role bindings

---
## Final State Summary
At completion:

- Every LayiCorp user is provisioned in Entra with full metadata.

- Every department/jobtitle group exists and is properly linked.

- Each department-level parent group (zzz-LayiCorp-XXX) organizes role hierarchy.

- Roles and permissions propagate automatically via group membership in subgroup level.

- The environment can be reconstructed from scratch using the provided scripts and CSVs.

---
## Future Enhancements
- Integrate automated role assignment using New-MgRoleManagementDirectoryRoleAssignment.

- Add state validation comparing CSV configuration to live Entra data.

- Extend to include license assignments or conditional access group policies.

---
## Technologies Used
- PowerShell 7+

- Microsoft Graph PowerShell SDK

- Microsoft Entra ID 

- CSV-driven configuration

- Log-based auditing

---
## Notes
This project demonstrates a practical, enterprise-grade implementation of Identity Lifecycle Automation using Entra ID, Powershell and Microsoft Graph.

Designed for clarity, scalability, and auditability. It allows complete environment rebuilds through configuration files alone.

---
## Summary
- LayiCorp Entra Automation =
Automated provisioning + Role-based structure + Auditable results.

- Adding a new user is now as simple as updating LayiCorp-Users.csv.
The system takes care of group placement and inherited permissions.

---
## Quick Start Setup
1. Install Required Module

Install-Module Microsoft.Graph -Scope CurrentUser

2. Connect to Microsoft Graph

Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "Directory.ReadWrite.All", "RoleManagement.ReadWrite.Directory"

3. Run the Provisioning Script

.\CreateUsers.ps1

4. Verify in Entra Admin Center
Go to Microsoft Entra Admin Center → Groups → Members
Confirm users appear under their correct groups and roles are inherited.

