
# Salesforce Duplicate Rule Creator

## Overview
Create Matching Rules and Duplicate Rules to prevent or flag duplicate records
in Salesforce. Deploy to target org following best practices.

## Input Required
Ask the user for:
- **Object API Name**: Target object (e.g., "Account", "Contact", "Lead", "Custom__c")
- **Matching Rule Name**: API name for the matching rule
- **Fields to Match**: List of fields with match methods (Exact, Fuzzy, etc.)
- **Duplicate Rule Name**: API name for the duplicate rule
- **Action on Insert**: Allow/Block with or without Alert
- **Action on Edit**: Allow/Block with or without Alert
- **Alert Text**: Message shown when duplicate detected
- **Security Filter**: Which users/profiles to apply (optional)
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/matchingRules
mkdir -p force-app/main/default/duplicateRules
```

### Step 2 — Create Matching Rule

#### Template A: Account Matching Rule
`force-app/main/default/matchingRules/$OBJECT_API_NAME.matchingRule-meta.xml`

> **Note**: One file per object — all matching rules for an object go in one file.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<MatchingRules xmlns="http://soap.sforce.com/2006/04/metadata">
    <matchingRules>
        <fullName>$MATCHING_RULE_NAME</fullName>
        <label>$MATCHING_RULE_LABEL</label>
        <description>$DESCRIPTION</description>
        <matchingRuleItems>

            <!-- FIELD 1: Company Name — Fuzzy Match -->
            <matchingRuleItems>
                <fieldName>Name</fieldName>
                <!-- Match Methods:
                     Exact: exact string match
                     FirstName: first name fuzzy
                     LastName: last name fuzzy  
                     Phone: normalizes phone numbers
                     Email: case-insensitive email
                     City: city fuzzy
                     Street: address fuzzy
                     Zip: zip/postal code
                     Title: title normalization
                     Acronym: handles abbreviations
                -->
                <matchingMethod>Fuzzy</matchingMethod>
                <!-- Blank field handling -->
                <blankValueBehavior>NullNotAllowed</blankValueBehavior>
            </matchingRuleItems>

            <!-- FIELD 2: Website — Exact Match -->
            <matchingRuleItems>
                <fieldName>Website</fieldName>
                <matchingMethod>Exact</matchingMethod>
                <blankValueBehavior>NullNotAllowed</blankValueBehavior>
            </matchingRuleItems>

            <!-- FIELD 3: Phone — Phone Normalization -->
            <matchingRuleItems>
                <fieldName>Phone</fieldName>
                <matchingMethod>Phone</matchingMethod>
                <blankValueBehavior>NullAllowed</blankValueBehavior>
            </matchingRuleItems>

        </matchingRuleItems>

        <!-- SOQL filter — optional additional condition -->
        <!-- <booleanFilter>1 AND (2 OR 3)</booleanFilter> -->

        <!-- Rule status: Active or Inactive -->
        <ruleStatus>Active</ruleStatus>
    </matchingRules>
</MatchingRules>
```

#### Template B: Contact Matching Rule
```xml
<?xml version="1.0" encoding="UTF-8"?>
<MatchingRules xmlns="http://soap.sforce.com/2006/04/metadata">
    <matchingRules>
        <fullName>Contact_Duplicate_Matching_Rule</fullName>
        <label>Contact Duplicate Matching</label>
        <description>Matches contacts by name and email</description>
        <matchingRuleItems>
            <matchingRuleItems>
                <fieldName>FirstName</fieldName>
                <matchingMethod>FirstName</matchingMethod>
                <blankValueBehavior>NullAllowed</blankValueBehavior>
            </matchingRuleItems>
            <matchingRuleItems>
                <fieldName>LastName</fieldName>
                <matchingMethod>LastName</matchingMethod>
                <blankValueBehavior>NullNotAllowed</blankValueBehavior>
            </matchingRuleItems>
            <matchingRuleItems>
                <fieldName>Email</fieldName>
                <matchingMethod>Email</matchingMethod>
                <blankValueBehavior>NullNotAllowed</blankValueBehavior>
            </matchingRuleItems>
        </matchingRuleItems>
        <booleanFilter>1 AND 2 AND 3</booleanFilter>
        <ruleStatus>Active</ruleStatus>
    </matchingRules>
</MatchingRules>
```

#### Template C: Custom Object Matching Rule
```xml
<?xml version="1.0" encoding="UTF-8"?>
<MatchingRules xmlns="http://soap.sforce.com/2006/04/metadata">
    <matchingRules>
        <fullName>$CUSTOM_OBJECT_Matching_Rule</fullName>
        <label>$CUSTOM_OBJECT Duplicate Matching</label>
        <description>Matches $CUSTOM_OBJECT records by key fields</description>
        <matchingRuleItems>
            <matchingRuleItems>
                <fieldName>Name</fieldName>
                <matchingMethod>Exact</matchingMethod>
                <blankValueBehavior>NullNotAllowed</blankValueBehavior>
            </matchingRuleItems>
            <matchingRuleItems>
                <fieldName>Email__c</fieldName>
                <matchingMethod>Email</matchingMethod>
                <blankValueBehavior>NullNotAllowed</blankValueBehavior>
            </matchingRuleItems>
        </matchingRuleItems>
        <ruleStatus>Active</ruleStatus>
    </matchingRules>
</MatchingRules>
```

### Step 3 — Create Duplicate Rule

`force-app/main/default/duplicateRules/$DUPLICATE_RULE_NAME.duplicateRule-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<DuplicateRule xmlns="http://soap.sforce.com/2006/04/metadata">

    <!-- Basic Info -->
    <fullName>$DUPLICATE_RULE_NAME</fullName>
    <label>$DUPLICATE_RULE_LABEL</label>
    <description>$DESCRIPTION</description>

    <!-- Rule is active -->
    <isActive>true</isActive>

    <!-- ACTIONS -->
    <!-- Action on INSERT (new record creation) -->
    <actionOnInsert>
        <!-- Allow: show alert but permit save | Block: prevent save -->
        <allow>true</allow>  <!-- true=Allow, false=Block -->
        <!-- Show alert to user -->
        <alert>true</alert>
    </actionOnInsert>

    <!-- Action on EDIT (updating existing record) -->
    <actionOnEdit>
        <allow>true</allow>
        <alert>true</alert>
    </actionOnEdit>

    <!-- Custom Alert Text -->
    <alertText>A duplicate record has been found. Please review the existing record before saving.</alertText>

    <!-- ==============================
         SECURITY FILTER (Optional)
         Specify who the rule applies to
    ============================== -->
    <!-- Apply to all users (no filter): leave empty -->
    <!-- Or filter by profile/role: -->
    <!--
    <duplicateRuleFilter>
        <booleanFilter>1</booleanFilter>
        <duplicateRuleFilterItems>
            <field>$Profile.Name</field>
            <table>User</table>
            <operation>equals</operation>
            <value>Sales User</value>
        </duplicateRuleFilterItems>
    </duplicateRuleFilter>
    -->

    <!-- ==============================
         MATCHING RULES REFERENCE
    ============================== -->
    <duplicateRuleMatchRules>

        <!-- Match against SAME object -->
        <matchRuleSObjectType>$OBJECT_API_NAME</matchRuleSObjectType>

        <!-- Reference the matching rule created in Step 2 -->
        <!-- Format: ObjectAPIName.$MATCHING_RULE_NAME -->
        <matchingRule>$OBJECT_API_NAME.$MATCHING_RULE_NAME</matchingRule>

        <!-- Which records to check duplicates against -->
        <!-- All: check all records | Current User's: only creator's records -->
        <objectMapping>
            <inputObject>$OBJECT_API_NAME</inputObject>
            <outputObject>$OBJECT_API_NAME</outputObject>
            <mappingFields>
                <!-- Map fields for cross-object matching if needed -->
                <!--
                <mappingFields>
                    <inputField>Email__c</inputField>
                    <outputField>Email__c</outputField>
                </mappingFields>
                -->
            </mappingFields>
        </objectMapping>

    </duplicateRuleMatchRules>

    <!-- Sort order when multiple duplicate rules exist -->
    <sortOrder>1</sortOrder>

    <!-- Operation on Duplicate -->
    <!-- Report: log in duplicate record set | None: just alert -->
    <operationOnInsert>All</operationOnInsert>
    <operationOnEdit>All</operationOnEdit>

</DuplicateRule>
```

### Step 4 — Block Duplicates Rule (Stricter)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<DuplicateRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Block_Duplicate_$OBJECT_NAME</fullName>
    <label>Block Duplicate $OBJECT_LABEL</label>
    <description>Blocks creation of duplicate $OBJECT_LABEL records entirely</description>
    <isActive>true</isActive>

    <!-- BLOCK on Insert -->
    <actionOnInsert>
        <allow>false</allow>  <!-- false = BLOCK -->
        <alert>true</alert>
    </actionOnInsert>

    <!-- BLOCK on Edit -->
    <actionOnEdit>
        <allow>false</allow>
        <alert>true</alert>
    </actionOnEdit>

    <alertText>This record appears to be a duplicate. You cannot save duplicate $OBJECT_LABEL records. Please search for the existing record.</alertText>

    <duplicateRuleMatchRules>
        <matchRuleSObjectType>$OBJECT_API_NAME</matchRuleSObjectType>
        <matchingRule>$OBJECT_API_NAME.$MATCHING_RULE_NAME</matchingRule>
        <objectMapping>
            <inputObject>$OBJECT_API_NAME</inputObject>
            <outputObject>$OBJECT_API_NAME</outputObject>
        </objectMapping>
    </duplicateRuleMatchRules>

    <sortOrder>1</sortOrder>
    <operationOnInsert>All</operationOnInsert>
    <operationOnEdit>All</operationOnEdit>
</DuplicateRule>
```

### Step 5 — Deploy in Correct Order

```bash
# CRITICAL: Matching Rules MUST be deployed before Duplicate Rules

# Step 5a: Deploy Matching Rule first
sf project deploy start \
  --source-dir force-app/main/default/matchingRules/$OBJECT_API_NAME.matchingRule-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# Verify matching rule is active
sf project retrieve start \
  --metadata "MatchingRule:$OBJECT_API_NAME.$MATCHING_RULE_NAME" \
  --target-org $ORG_ALIAS

# Step 5b: Deploy Duplicate Rule
sf project deploy start \
  --source-dir force-app/main/default/duplicateRules/$DUPLICATE_RULE_NAME.duplicateRule-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# Verify
sf project retrieve start \
  --metadata "DuplicateRule:$DUPLICATE_RULE_NAME" \
  --target-org $ORG_ALIAS
```


---

## Matching Methods Reference

| Method | Best Used For | Notes |
|--------|--------------|-------|
| `Exact` | Codes, IDs, Emails | Case-insensitive |
| `Fuzzy` | Names, Companies | Handles typos & variations |
| `FirstName` | First Names | Handles nicknames (Bob/Robert) |
| `LastName` | Last Names | Handles prefix/suffix |
| `Email` | Email fields | Normalizes format |
| `Phone` | Phone fields | Strips formatting |
| `City` | City names | Handles abbreviations |
| `Street` | Street addresses | Handles abbreviations |
| `Zip` | ZIP/Postal codes | Normalizes format |

---

## Best Practices Checklist
- [ ] **Matching Rule Before Duplicate Rule**: Always deploy matching rule first
- [ ] **Start with Alert, Not Block**: Phase in blocking after reviewing duplicates
- [ ] **Test in Sandbox**: Always test with real data patterns in sandbox
- [ ] **Clean Existing Data First**: Fix existing duplicates before activating rules
- [ ] **Alert Text**: Write clear, actionable messages for end users
- [ ] **Fuzzy for Names**: Use fuzzy matching for company/person names
- [ ] **Exact for Emails/Codes**: Exact match prevents over-triggering
- [ ] **Admin Override**: Admins can bypass in Setup if needed
- [ ] **Report Mode**: Use "Allow with Alert" initially to log duplicates
- [ ] **Performance**: Too many matching fields can slow record saves 
