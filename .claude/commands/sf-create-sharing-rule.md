
# Salesforce Sharing Rule Creator

## Overview
Create Sharing Rules to extend record access beyond the org-wide defaults (OWD).
Sharing rules grant additional access to specific roles, groups, or users based
on record ownership or field criteria. They can only **expand** access — never
restrict it below the OWD.

**Two types:**
- **Criteria-Based** — share records where a field value matches a condition
  (e.g., `Status__c = "Active"`). Best when access depends on record content.
- **Owner-Based** — share records owned by a specific role/group with another
  role/group. Best when access depends on who created the record.

> **Important:** `Application__c` uses `ControlledByParent` sharing (Master-Detail).
> It **cannot** have sharing rules — access follows the parent record automatically.

---

## Input Required
Ask the user for:
- **Object API Name**: Target object (`Candidate__c`, `Job_Position__c`, `Interview__c`, `Offer__c`, `Employee__c`)
- **Sharing Rule Name**: API name (e.g., `Share_Active_Candidates_With_Recruiters`)
- **Sharing Rule Label**: Display label
- **Rule Type**: `Criteria-Based` or `Owner-Based`
- **Criteria Field & Value** *(criteria-based only)*: Field API name and value to match (e.g., `Status__c = "Active"`)
- **Owned By** *(owner-based only)*: Role or group whose records to share (e.g., `HR_Manager`)
- **Share With**: Role or group receiving access (e.g., `Recruiter`, `RoleAndSubordinates:VP_of_Human_Resources`)
- **Access Level**: `Read` (view only) or `Edit` (view and edit)
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/sharingRules
```

---

### Step 2 — Template A: Criteria-Based Sharing Rule

**Concrete example:** Share `Candidate__c` records where `Status__c = "Active"` with the Recruiter role, granting Edit access.

`force-app/main/default/sharingRules/Candidate__c.sharingRules-meta.xml`

> **Note:** One file per object — all sharing rules for an object go in a single file.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<SharingRules xmlns="http://soap.sforce.com/2006/04/metadata">

    <!-- CRITERIA-BASED SHARING RULE -->
    <sharingCriteriaRules>
        <fullName>$RULE_NAME</fullName>
        <label>$RULE_LABEL</label>
        <description>$DESCRIPTION</description>

        <!--
            ACCESS LEVEL OPTIONS:
            Read  — view records only
            Edit  — view and edit records
            (Cannot exceed the object's OWD setting)
        -->
        <accessLevel>Edit</accessLevel>

        <!-- CRITERIA: field conditions that trigger sharing -->
        <criteriaItems>
            <field>Status__c</field>
            <!--
                OPERATION OPTIONS:
                equals | notEqual | lessThan | greaterThan |
                lessOrEqual | greaterOrEqual | contains | notContain |
                startsWith | includes | excludes
            -->
            <operation>equals</operation>
            <value>Active</value>
        </criteriaItems>

        <!-- Add more criteria items for AND conditions -->
        <!--
        <criteriaItems>
            <field>Department__c</field>
            <operation>equals</operation>
            <value>Engineering</value>
        </criteriaItems>
        -->

        <!-- Boolean filter for complex AND/OR logic (optional) -->
        <!-- <booleanFilter>1 AND 2</booleanFilter> -->

        <!-- WHO GETS ACCESS -->
        <sharedTo>
            <!--
                SHARED-TO TYPE OPTIONS:
                <role>           — a specific role only
                <roleAndSubordinates> — role + all roles below it in hierarchy
                <group>          — a public group
                <queue>          — a queue
                <allInternalUsers> — every internal (non-portal) user
            -->
            <role>Recruiter</role>
        </sharedTo>
    </sharingCriteriaRules>

</SharingRules>
```

---

### Step 3 — Template B: Owner-Based Sharing Rule

**Concrete example:** Share `Job_Position__c` records owned by `Hiring_Manager_IT` with the `Recruiter` role.

`force-app/main/default/sharingRules/Job_Position__c.sharingRules-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<SharingRules xmlns="http://soap.sforce.com/2006/04/metadata">

    <!-- OWNER-BASED SHARING RULE -->
    <sharingOwnerRules>
        <fullName>Share_IT_Positions_With_Recruiters</fullName>
        <label>Share IT Positions With Recruiters</label>
        <description>Gives Recruiters read/edit access to Job Positions owned by Hiring Managers in IT</description>

        <accessLevel>Edit</accessLevel>

        <!-- WHO OWNS THE RECORDS (source role/group) -->
        <sharedFrom>
            <role>Hiring_Manager_IT</role>
            <!-- Or share from a role and all its subordinates: -->
            <!-- <roleAndSubordinates>VP_of_Human_Resources</roleAndSubordinates> -->
        </sharedFrom>

        <!-- WHO GETS ACCESS (target role/group) -->
        <sharedTo>
            <role>Recruiter</role>
        </sharedTo>
    </sharingOwnerRules>

</SharingRules>
```

---

### Step 4 — Template C: Multiple Rules in One File

When an object needs more than one sharing rule, nest them all in the same file:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<SharingRules xmlns="http://soap.sforce.com/2006/04/metadata">

    <!-- Rule 1: Criteria-Based -->
    <sharingCriteriaRules>
        <fullName>Share_Active_Candidates_With_Recruiters</fullName>
        <label>Share Active Candidates With Recruiters</label>
        <description>Recruiters can view and edit active candidate profiles</description>
        <accessLevel>Edit</accessLevel>
        <criteriaItems>
            <field>Status__c</field>
            <operation>equals</operation>
            <value>Active</value>
        </criteriaItems>
        <sharedTo>
            <role>Recruiter</role>
        </sharedTo>
    </sharingCriteriaRules>

    <!-- Rule 2: Owner-Based -->
    <sharingOwnerRules>
        <fullName>Share_HR_Candidates_With_VP</fullName>
        <label>Share HR Manager Candidates With VP HR</label>
        <description>VP of HR sees all candidates owned by HR Managers</description>
        <accessLevel>Read</accessLevel>
        <sharedFrom>
            <roleAndSubordinates>HR_Manager</roleAndSubordinates>
        </sharedFrom>
        <sharedTo>
            <role>VP_of_Human_Resources</role>
        </sharedTo>
    </sharingOwnerRules>

</SharingRules>
```

---

### Step 5 — Deploy

```bash
# Deploy sharing rules for a single object
sf project deploy start \
  --source-dir force-app/main/default/sharingRules/$OBJECT_API_NAME.sharingRules-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# Deploy all sharing rules at once
sf project deploy start \
  --source-dir force-app/main/default/sharingRules \
  --target-org $ORG_ALIAS \
  --wait 15
```

### Step 6 — Verify

```bash
# Retrieve to confirm deployment
sf project retrieve start \
  --metadata "SharingRules:$OBJECT_API_NAME" \
  --target-org $ORG_ALIAS

# Confirm in org UI:
# Setup → Security → Sharing Settings → scroll to object section
```

---

## Object Eligibility Reference

| Object | Sharing Model | Sharing Rules? |
|---|---|---|
| `Candidate__c` | Private (OWD) | ✅ Eligible |
| `Job_Position__c` | Private (OWD) | ✅ Eligible |
| `Application__c` | ControlledByParent (Master-Detail) | ❌ Not eligible |
| `Interview__c` | Private (OWD) | ✅ Eligible |
| `Offer__c` | Private (OWD) | ✅ Eligible |
| `Employee__c` | Private (OWD) | ✅ Eligible |

---

## SharedTo / SharedFrom Types Reference

| XML Tag | Who Gets Access |
|---|---|
| `<role>RoleName</role>` | Users in that exact role only |
| `<roleAndSubordinates>RoleName</roleAndSubordinates>` | Role + all roles below it in the hierarchy |
| `<group>GroupName</group>` | Members of a public group |
| `<queue>QueueName</queue>` | Members of a queue |
| `<allInternalUsers/>` | All internal (non-community) users |

**Project roles available:** `CEO`, `VP_of_Human_Resources`, `HR_Manager`, `Senior_Recruiter`, `Recruiter`, `Hiring_Manager_IT`, `Hiring_Manager_Sales`, `Hiring_Manager_Finance`

---

## Access Level Reference

| Value | Meaning | Notes |
|---|---|---|
| `Read` | View records only | Minimum recommended |
| `Edit` | View and edit records | Cannot grant Delete; use sparingly |

Access level cannot exceed the object's OWD. If OWD is `Read Only`, sharing rules can only grant `Read`.

---

## Criteria Operation Reference

| Operation | Use When |
|---|---|
| `equals` | Exact match (picklist, text, boolean) |
| `notEqual` | Exclude a specific value |
| `contains` | Text field contains substring |
| `startsWith` | Text starts with a value |
| `includes` | Multi-select picklist includes value |
| `excludes` | Multi-select picklist excludes value |
| `lessThan` / `greaterThan` | Numeric or date comparisons |

---

## Best Practices Checklist
- [ ] **Never target Application__c** — it is ControlledByParent; sharing rules are ignored
- [ ] **Least privilege**: default to `Read`; only use `Edit` when users must modify records
- [ ] **Criteria-based for content-driven access** — e.g., share by `Status__c`, `Department__c`
- [ ] **Owner-based for role-driven access** — e.g., HR Manager records shared with VP HR
- [ ] **One file per object** — all rules for the same object belong in a single XML file
- [ ] **RoleAndSubordinates for management visibility** — use when a manager needs to see their team's records
- [ ] **Verify OWD first** — sharing rules only expand access; OWD must be Private or Public Read Only
- [ ] **No sharing rules needed if OWD is Public Read/Write** — everyone already has full access
- [ ] **Test in sandbox** — always validate rule logic before deploying to production
- [ ] **Check Setup → Sharing Settings** after deployment to confirm rule appears and is active
