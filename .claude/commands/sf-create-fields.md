# Salesforce Custom Fields Creator

## Overview
Create multiple Custom Fields on a Salesforce Object with proper configuration,
field-level security, and deploy to the target org.

## Input Required
Ask the user for:
- **Object API Name**: Target object (e.g., "Project__c" or "Account")
- **Fields to Create**: List of fields with details:
  - Field Label
  - Field API Name
  - Field Type (Text, Number, Currency, Date, DateTime, Picklist, Lookup, etc.)
  - Type-specific settings (length, decimal places, picklist values, etc.)
  - Required (Yes/No)
  - Unique (Yes/No)
  - External ID (Yes/No)
  - Help Text
  - Description
  - Default Value
- **Field-Level Security**: Which profiles/permission sets get Read/Edit access
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME/fields
```

### Step 2 — Generate Field Metadata Files

#### 2A — Text Field
`force-app/main/default/objects/$OBJECT_API_NAME/fields/$FIELD_NAME__c.field-meta.xml`
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>$FIELD_DESCRIPTION</description>
    <inlineHelpText>$HELP_TEXT</inlineHelpText>
    <type>Text</type>
    <length>255</length>
    <required>false</required>
    <unique>false</unique>
    <externalId>false</externalId>
    <caseSensitive>false</caseSensitive>
    <trackFeedHistory>true</trackFeedHistory>
    <trackHistory>true</trackHistory>
</CustomField>
```

#### 2B — Number Field
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>$FIELD_DESCRIPTION</description>
    <inlineHelpText>$HELP_TEXT</inlineHelpText>
    <type>Number</type>
    <precision>18</precision>
    <scale>2</scale>        <!-- Decimal places -->
    <required>false</required>
    <unique>false</unique>
    <externalId>false</externalId>
    <trackHistory>true</trackHistory>
</CustomField>
```

#### 2C — Currency Field
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>$FIELD_DESCRIPTION</description>
    <inlineHelpText>$HELP_TEXT</inlineHelpText>
    <type>Currency</type>
    <precision>18</precision>
    <scale>2</scale>
    <required>false</required>
    <trackHistory>true</trackHistory>
</CustomField>
```

#### 2D — Date & DateTime Fields
```xml
<!-- Date -->
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>Date</type>
    <required>false</required>
    <trackHistory>true</trackHistory>
</CustomField>

<!-- DateTime -->
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>DateTime</type>
    <required>false</required>
    <trackHistory>true</trackHistory>
</CustomField>
```

#### 2E — Picklist Field
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>$FIELD_DESCRIPTION</description>
    <inlineHelpText>$HELP_TEXT</inlineHelpText>
    <type>Picklist</type>
    <required>false</required>
    <trackHistory>true</trackHistory>
    <valueSet>
        <restricted>true</restricted>   <!-- Restrict to defined values only -->
        <valueSetDefinition>
            <sorted>false</sorted>
            <value>
                <fullName>Value_1</fullName>
                <label>Value 1</label>
                <default>true</default>
            </value>
            <value>
                <fullName>Value_2</fullName>
                <label>Value 2</label>
                <default>false</default>
            </value>
            <value>
                <fullName>Value_3</fullName>
                <label>Value 3</label>
                <default>false</default>
            </value>
        </valueSetDefinition>
    </valueSet>
</CustomField>
```

#### 2F — Multi-Select Picklist
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>MultiselectPicklist</type>
    <visibleLines>4</visibleLines>
    <required>false</required>
    <valueSet>
        <restricted>true</restricted>
        <valueSetDefinition>
            <sorted>false</sorted>
            <value>
                <fullName>Option_1</fullName>
                <label>Option 1</label>
                <default>false</default>
            </value>
            <value>
                <fullName>Option_2</fullName>
                <label>Option 2</label>
                <default>false</default>
            </value>
        </valueSetDefinition>
    </valueSet>
</CustomField>
```

#### 2G — Checkbox Field
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>$FIELD_DESCRIPTION</description>
    <type>Checkbox</type>
    <defaultValue>false</defaultValue>
    <trackHistory>true</trackHistory>
</CustomField>
```

#### 2H — Long Text Area / Rich Text
```xml
<!-- Long Text Area -->
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>LongTextArea</type>
    <length>32768</length>
    <visibleLines>5</visibleLines>
</CustomField>

<!-- Rich Text Area -->
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>Html</type>
    <length>32768</length>
    <visibleLines>10</visibleLines>
</CustomField>
```

#### 2I — Email, Phone, URL Fields
```xml
<!-- Email -->
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>Email</type>
    <required>false</required>
    <unique>false</unique>
</CustomField>

<!-- Phone -->
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>Phone</type>
    <required>false</required>
</CustomField>

<!-- URL -->
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <type>Url</type>
    <required>false</required>
</CustomField>
```

#### 2J — Formula Field
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>$FIELD_DESCRIPTION</description>
    <type>Summary</type>
    <!-- Formula Return Type: Text | Number | Currency | Percent | Date | DateTime | Checkbox -->
    <formula>$FORMULA_EXPRESSION</formula>
    <formulaTreatBlanksAs>BlankAsZero</formulaTreatBlanksAs>
</CustomField>
```

### Step 3 — Create Field Permissions (Permission Set)
`force-app/main/default/permissionsets/$PERMSET_NAME.permissionset-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>$OBJECT_LABEL Field Access</label>
    <fieldPermissions>
        <editable>true</editable>
        <field>$OBJECT_API_NAME.$FIELD_NAME__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <!-- Add more fields here -->
</PermissionSet>
```

### Step 4 — Validate & Deploy
```bash
# Validate all fields
sf project deploy validate \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME/fields \
  --target-org $ORG_ALIAS

# Deploy fields
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME/fields \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# Also deploy parent object if first time
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME \
  --target-org $ORG_ALIAS \
  --wait 15
```

### Step 5 — Verify Fields
```bash
# Check via SOQL
sf data query \
  --query "SELECT QualifiedApiName, Label, DataType FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName = '$OBJECT_API_NAME' AND IsCustom = true" \
  --target-org $ORG_ALIAS

# Open in Object Manager
sf org open \
  --path /lightning/setup/ObjectManager/$OBJECT_API_NAME/FieldsAndRelationships/view \
  --target-org $ORG_ALIAS
```

---

## Best Practices Checklist
- [ ] **Meaningful Names**: `Project_Budget__c` not `Field1__c`
- [ ] **Always Add Help Text**: Inline help reduces support tickets
- [ ] **Always Add Description**: For admin documentation
- [ ] **Track History**: Enable on important fields for audit trails
- [ ] **Restrict Picklists**: Always use `<restricted>true</restricted>` unless free-form needed
- [ ] **Field-Level Security**: Grant via Permission Sets, not Profiles
- [ ] **Required vs Validation Rules**: Prefer Validation Rules for conditional requirements
- [ ] **Avoid Excessive Required Fields**: Blocks data migration
- [ ] **Formula Field Blanks**: Always specify `formulaTreatBlanksAs`
- [ ] **Text Length**: Don't default to 255; use appropriate length
- [ ] **External ID**: Use for integration fields that map to external systems

---

## Output Expected
1. ✅ All field XML files created in correct directory
2. ✅ Permission Set updated with field access
3. ✅ Validated against org (no errors)
4. ✅ Deployed to `$ORG_ALIAS`
5. ✅ Fields visible in Object Manager 

