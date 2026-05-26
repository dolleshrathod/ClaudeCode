
# Salesforce Permission Set Creator

## Overview
Create Permission Sets to grant additional access to users beyond their profile.
Permission sets can only **expand** access — they never restrict it. Assign them
to individual users regardless of profile, making them the preferred mechanism
for access control in modern Salesforce orgs.

**Key principle:** Profiles set the baseline (minimum access); Permission Sets
add targeted access on top. Always build permission sets for specific roles or
tasks rather than editing profiles directly.

> **Session-Based Permission Sets:** If `hasActivationRequired` is `true`, the
> permission set is only active during a specific session (advanced use case).
> Default is `false` for standard always-on access.

---

## Input Required
Ask the user for:
- **Permission Set Name**: API name (e.g., `Onboarding_Team`, `Interview_Panel_Access`)
- **Label**: Display name shown in Setup
- **Description**: What this permission set is for and who it targets
- **Objects**: List of objects and their CRUD level (Create/Read/Edit/Delete + ViewAll/ModifyAll)
- **Field Permissions**: Specific fields needing read or edit access
- **Tab Visibility**: `Visible`, `Available`, or `Hidden` per tab
- **User Permissions**: System-level permissions (e.g., `RunReports`)
- **App Visibility**: Which Lightning app should be visible
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/permissionsets
```

---

### Step 2 — Template A: Full Admin Permission Set

**Concrete example:** `HR_Admin` — full CRUD + Modify All + View All on every HR object.

`force-app/main/default/permissionsets/HR_Admin.permissionset-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <description>Full administrative access to all HR objects. Assign to HR system administrators only.</description>
    <hasActivationRequired>false</hasActivationRequired>
    <label>HR Admin</label>

    <!-- ============================================================
         OBJECT PERMISSIONS
         Repeat one <objectPermissions> block per object.
    ============================================================ -->

    <!-- Candidate__c: Full CRUD + View All + Modify All -->
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>true</modifyAllRecords>   <!-- can edit/delete any record regardless of ownership -->
        <object>Candidate__c</object>
        <viewAllRecords>true</viewAllRecords>       <!-- can see all records regardless of sharing rules -->
    </objectPermissions>

    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>true</modifyAllRecords>
        <object>Job_Position__c</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>

    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>true</modifyAllRecords>
        <object>Application__c</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>

    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>true</modifyAllRecords>
        <object>Interview__c</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>

    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>true</modifyAllRecords>
        <object>Offer__c</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>

    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>true</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>true</modifyAllRecords>
        <object>Employee__c</object>
        <viewAllRecords>true</viewAllRecords>
    </objectPermissions>

    <!-- ============================================================
         TAB SETTINGS
         Repeat one <tabSettings> block per tab.
         Visibility: Visible | Available | Hidden
    ============================================================ -->
    <tabSettings>
        <tab>Candidate__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Job_Position__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Application__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Interview__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Offer__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>
    <tabSettings>
        <tab>Employee__c</tab>
        <visibility>Visible</visibility>
    </tabSettings>

    <!-- ============================================================
         USER PERMISSIONS
         System-level permissions not tied to a specific object.
    ============================================================ -->
    <userPermissions>
        <enabled>true</enabled>
        <name>RunReports</name>
    </userPermissions>

</PermissionSet>
```

---

### Step 3 — Template B: Role-Based Read/Write Permission Set

**Concrete example:** `Onboarding_Team` — Read/Create/Edit on `Job_Position__c` (no Delete), explicit field-level permissions on key fields, tab set to Hidden.

`force-app/main/default/permissionsets/Onboarding_Team.permissionset-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <description>Access for the Onboarding Team to view and manage Job Positions during the hiring process. No delete rights.</description>
    <hasActivationRequired>false</hasActivationRequired>
    <label>Onboarding Team</label>

    <!-- Job_Position__c: Read + Create + Edit (no Delete, no ModifyAll) -->
    <objectPermissions>
        <allowCreate>true</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Job_Position__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>

    <!-- ============================================================
         FIELD-LEVEL PERMISSIONS
         Always pair field permissions with the matching object permissions.
         Repeat one <fieldPermissions> block per field.
         Format: ObjectAPIName.FieldAPIName__c
    ============================================================ -->

    <!-- Job_Position__c fields: read + edit -->
    <fieldPermissions>
        <editable>true</editable>
        <field>Job_Position__c.Status__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>true</editable>
        <field>Job_Position__c.Department__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>true</editable>
        <field>Job_Position__c.Budget__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>true</editable>
        <field>Job_Position__c.Number_of_Openings__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <!-- Read-only field (e.g., roll-up summary — cannot be edited) -->
    <fieldPermissions>
        <editable>false</editable>
        <field>Job_Position__c.Total_Applications__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>false</editable>
        <field>Job_Position__c.Offers_Extended__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <!-- Tab hidden — users access records via the app, not a dedicated tab -->
    <tabSettings>
        <tab>Job_Position__c</tab>
        <visibility>Hidden</visibility>
    </tabSettings>

    <userPermissions>
        <enabled>true</enabled>
        <name>RunReports</name>
    </userPermissions>

</PermissionSet>
```

---

### Step 4 — Template C: Field-Level Only Permission Set

**Concrete example:** `Interview_Panel_Access` — minimal object permissions, read/edit access to specific interview fields only.

`force-app/main/default/permissionsets/Interview_Panel_Access.permissionset-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <description>Grants interview panel members ability to submit feedback and ratings on interview records. Read-only on candidates and positions.</description>
    <hasActivationRequired>false</hasActivationRequired>
    <label>Interview Panel Access</label>

    <!-- Interview__c: Read + Edit (for submitting feedback) -->
    <objectPermissions>
        <allowCreate>false</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>true</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Interview__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>

    <!-- Candidate__c: Read-only (context for the interview) -->
    <objectPermissions>
        <allowCreate>false</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>false</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Candidate__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>

    <!-- Job_Position__c: Read-only -->
    <objectPermissions>
        <allowCreate>false</allowCreate>
        <allowDelete>false</allowDelete>
        <allowEdit>false</allowEdit>
        <allowRead>true</allowRead>
        <modifyAllRecords>false</modifyAllRecords>
        <object>Job_Position__c</object>
        <viewAllRecords>false</viewAllRecords>
    </objectPermissions>

    <!-- Interview fields: Feedback and Rating are editable; others read-only -->
    <fieldPermissions>
        <editable>true</editable>
        <field>Interview__c.Feedback__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>true</editable>
        <field>Interview__c.Rating__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>false</editable>
        <field>Interview__c.Interview_Date__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <fieldPermissions>
        <editable>false</editable>
        <field>Interview__c.Status__c</field>
        <readable>true</readable>
    </fieldPermissions>

    <tabSettings>
        <tab>Interview__c</tab>
        <visibility>Available</visibility>
    </tabSettings>

</PermissionSet>
```

---

### Step 5 — Deploy

```bash
# Deploy a single permission set
sf project deploy start \
  --source-dir force-app/main/default/permissionsets/$PERMISSION_SET_NAME.permissionset-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 10 \
  --verbose

# Deploy all permission sets at once
sf project deploy start \
  --source-dir force-app/main/default/permissionsets \
  --target-org $ORG_ALIAS \
  --wait 10
```

### Step 6 — Assign to a User

```bash
# Assign by username
sf org assign permset \
  --name $PERMISSION_SET_NAME \
  --on-behalf-of $USERNAME \
  --target-org $ORG_ALIAS

# Assign to the default user (yourself)
sf org assign permset \
  --name $PERMISSION_SET_NAME \
  --target-org $ORG_ALIAS
```

### Step 7 — Verify

```bash
# Retrieve to confirm deployment
sf project retrieve start \
  --metadata "PermissionSet:$PERMISSION_SET_NAME" \
  --target-org $ORG_ALIAS

# Open org to confirm in UI:
# Setup → Users → Permission Sets → select set → View Users / Assigned Users
sf org open --target-org $ORG_ALIAS
```

---

## Object Permissions Reference

| Flag | Meaning | Notes |
|---|---|---|
| `allowRead` | View records | Minimum required for any access |
| `allowCreate` | Create new records | Requires `allowRead` |
| `allowEdit` | Edit existing records | Requires `allowRead` |
| `allowDelete` | Delete records | Requires `allowRead` + `allowEdit` |
| `viewAllRecords` | See all records, ignoring sharing rules | Use for managers/admins |
| `modifyAllRecords` | Edit/delete any record, ignoring sharing rules | Use sparingly; HR Admin only |

---

## Tab Visibility Reference

| Value | Behavior |
|---|---|
| `Visible` | Tab appears in the app nav bar by default |
| `Available` | Tab can be added by the user; hidden by default |
| `Hidden` | Tab is not accessible via navigation |

---

## Common User Permissions

| Permission Name | What It Grants |
|---|---|
| `RunReports` | Run and view reports |
| `ViewAllData` | Read all records org-wide (bypasses sharing) |
| `ManageUsers` | Create and edit users |
| `ModifyAllData` | Edit/delete all records org-wide |
| `ViewSetup` | Read-only access to Setup pages |
| `ExportReport` | Export report data to CSV/Excel |

> Only add `ViewAllData` or `ModifyAllData` when truly required. These bypass all sharing rules and OWD settings.

---

## Project Objects & Their Key Fields

| Object | Editable Fields | Read-Only Fields |
|---|---|---|
| `Job_Position__c` | `Status__c`, `Department__c`, `Budget__c`, `Number_of_Openings__c`, `Hiring_Manager__c`, `Job_Description__c`, `Min_Experience__c` | `Total_Applications__c`, `Selected_Candidates__c`, `Rejected_Applications__c`, `Offers_Extended__c` (roll-ups) |
| `Candidate__c` | `Status__c`, `Phone__c`, `Expected_CTC__c`, `Source__c`, `Sub_Source__c`, `LinkedIn_URL__c` | `Candidate_Score__c`, `Accepted_Offers__c`, `Completed_Interviews__c` (formula/roll-ups) |
| `Interview__c` | `Feedback__c`, `Rating__c`, `Interview_Date__c`, `Status__c` | `Candidate__c`, `Job_Position__c` (lookups) |
| `Offer__c` | `Status__c`, `Salary__c`, `CTC_Hike__c` | `Candidate__c`, `Job_Position__c` (lookups) |
| `Employee__c` | `Status__c`, `Department__c`, `Joining_Date__c`, `Manager__c` | `Employee_ID__c` (auto), `Tenure_Days__c` (formula), `Candidate__c` (lookup) |

---

## Best Practices Checklist
- [ ] **Permission sets over profiles** — never modify the Standard User profile; use permission sets for all access additions
- [ ] **Least privilege** — start with `allowRead` only; add Create/Edit/Delete only as needed
- [ ] **No `modifyAllRecords` unless truly required** — grant this only to HR Admin; it bypasses all sharing rules
- [ ] **Always pair field permissions with object permissions** — a field permission without matching object read access does nothing
- [ ] **Roll-up and formula fields are never editable** — always set `<editable>false</editable>` for these
- [ ] **Tab visibility** — set `Visible` for objects the user actively works in, `Available` for reference objects, `Hidden` when navigating via app only
- [ ] **Deploy before assigning** — the permission set must exist in the org before `sf org assign permset` works
- [ ] **`hasActivationRequired: false`** — use `true` only for session-based permission sets (advanced security pattern)
- [ ] **One permission set per role/task** — group related permissions together; don't create one giant set
- [ ] **Verify assignment** — after assigning, open Setup → Permission Sets → Assigned Users to confirm
