# Salesforce Validation Rule Creator

## Overview
Create robust Validation Rules on Salesforce objects to enforce data quality
with proper error messages and conditional logic. Deploy to target org.

## Input Required
Ask the user for:
- **Object API Name**: Target object
- **Rule Name**: API name (e.g., "Require_Close_Date_When_Stage_Closed")
- **Rule Label**: Display name
- **Description**: What the rule enforces
- **Error Condition Formula**: The formula that returns TRUE when data is INVALID
- **Error Message**: User-friendly message shown when rule fires
- **Error Location**: Top of page or specific field name
- **Active**: Yes/No
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME/validationRules
```

### Step 2 — Validation Rule Templates

#### Template A: Required Field Conditional
`force-app/main/default/objects/$OBJECT_API_NAME/validationRules/$RULE_NAME.validationRule-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<ValidationRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$RULE_NAME</fullName>
    <active>true</active>
    <description>$DESCRIPTION — Enforces $RULE_PURPOSE</description>
    
    <!--
        ERROR CONDITION FORMULA:
        Returns TRUE when data is INVALID (rule fires)
        Returns FALSE when data is VALID (rule does not fire)
    -->
    <errorConditionFormula>
        AND(
            ISPICKVAL(Status__c, "Closed"),
            ISBLANK(Close_Date__c)
        )
    </errorConditionFormula>
    
    <!-- User-facing error message -->
    <errorMessage>Close Date is required when Status is Closed. Please enter a Close Date.</errorMessage>
    
    <!-- Error location: field API name OR leave empty for page-level -->
    <errorDisplayField>Close_Date__c</errorDisplayField>
</ValidationRule>
```

#### Template B: Date Validation
```xml
<?xml version="1.0" encoding="UTF-8"?>
<ValidationRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>End_Date_After_Start_Date</fullName>
    <active>true</active>
    <description>Ensures End Date is always after Start Date</description>
    <errorConditionFormula>
        AND(
            NOT(ISBLANK(Start_Date__c)),
            NOT(ISBLANK(End_Date__c)),
            End_Date__c &lt; Start_Date__c
        )
    </errorConditionFormula>
    <errorMessage>End Date must be on or after the Start Date.</errorMessage>
    <errorDisplayField>End_Date__c</errorDisplayField>
</ValidationRule>
```

#### Template C: Number Range Validation
```xml
<?xml version="1.0" encoding="UTF-8"?>
<ValidationRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Discount_Percentage_Range</fullName>
    <active>true</active>
    <description>Discount must be between 0% and 100%</description>
    <errorConditionFormula>
        OR(
            Discount__c &lt; 0,
            Discount__c &gt; 100
        )
    </errorConditionFormula>
    <errorMessage>Discount must be between 0 and 100 percent.</errorMessage>
    <errorDisplayField>Discount__c</errorDisplayField>
</ValidationRule>
```

#### Template D: Email Format Validation
```xml
<?xml version="1.0" encoding="UTF-8"?>
<ValidationRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Valid_Email_Format</fullName>
    <active>true</active>
    <description>Validates email format using regex</description>
    <errorConditionFormula>
        AND(
            NOT(ISBLANK(Custom_Email__c)),
            NOT(REGEX(Custom_Email__c, 
                "^[a-zA-Z0-9._%+\\-]+@[a-zA-Z0-9.\\-]+\\.[a-zA-Z]{2,}$"))
        )
    </errorConditionFormula>
    <errorMessage>Please enter a valid email address (e.g., user@example.com).</errorMessage>
    <errorDisplayField>Custom_Email__c</errorDisplayField>
</ValidationRule>
```
#### Template G: Regex Pattern Validation (Phone)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<ValidationRule xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Valid_Phone_Format</fullName>
    <active>true</active>
    <description>Validates US phone format: (XXX) XXX-XXXX</description>
    <errorConditionFormula>
        AND(
            NOT(ISBLANK(Phone__c)),
            NOT(REGEX(Phone__c, "^\\(\\d{3}\\) \\d{3}-\\d{4}$"))
        )
    </errorConditionFormula>
    <errorMessage>Phone must be in format: (555) 555-5555</errorMessage>
    <errorDisplayField>Phone__c</errorDisplayField>
</ValidationRule>
```

### Step 3 — Deploy Validation Rules

```bash
# Deploy specific validation rule
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME/validationRules/$RULE_NAME.validationRule-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 10 \
  --verbose

# Deploy all validation rules for an object
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME/validationRules \
  --target-org $ORG_ALIAS \
  --wait 10

# Verify deployment
sf project retrieve start \
  --metadata "ValidationRule:$OBJECT_API_NAME.$RULE_NAME" \
  --target-org $ORG_ALIAS
```

### Step 4 — Deactivate for Data Migration (if needed)
```bash
# Temporarily retrieve and deactivate
sf project retrieve start \
  --metadata "ValidationRule:$OBJECT_API_NAME.$RULE_NAME" \
  --target-org $ORG_ALIAS

# Change <active>true</active> to <active>false</active>
# Then redeploy
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME/validationRules/$RULE_NAME.validationRule-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 10

# IMPORTANT: Re-enable after migration
```



## Common Formula Functions Reference

| Function | Purpose | Example |
|----------|---------|---------|
| `ISBLANK(field)` | Check if field is empty | `ISBLANK(Email__c)` |
| `ISPICKVAL(field, 'val')` | Check picklist value | `ISPICKVAL(Status__c, "Closed")` |
| `ISNEW()` | True only on record creation | `ISNEW()` |
| `ISCHANGED(field)` | True if field value changed | `ISCHANGED(Status__c)` |
| `PRIORVALUE(field)` | Value before edit | `PRIORVALUE(Status__c)` |
| `AND(...)` | All conditions true | `AND(cond1, cond2)` |
| `OR(...)` | Any condition true | `OR(cond1, cond2)` |
| `NOT(...)` | Negate condition | `NOT(ISBLANK(Name))` |
| `REGEX(field, pattern)` | Pattern match | `REGEX(Phone, "pattern")` |
| `LEN(field)` | String length | `LEN(Name) > 50` |
| `$Profile.Name` | Current user's profile | `$Profile.Name = "Admin"` |
| `$UserRole.DeveloperName` | Current user's role | `$UserRole.DeveloperName` |

---

## Best Practices Checklist
- [ ] **Clear Error Messages**: Write for end users, not developers
- [ ] **Error Field Placement**: Place error on relevant field, not just top of page
- [ ] **Profile Bypass**: Always add System Administrator bypass
- [ ] **ISNEW() Check**: Use to avoid blocking record creation unnecessarily
- [ ] **Test Coverage**: Test both valid and invalid scenarios
- [ ] **Deactivate for Migration**: Always disable during bulk data loads
- [ ] **Descriptive Names**: Rule name should describe what it enforces
- [ ] **Performance**: Avoid complex nested formulas on high-volume objects
- [ ] **Document**: Always fill in description field
- [ ] **Combine Conditions**: One rule per concept; don't overcomplicate
