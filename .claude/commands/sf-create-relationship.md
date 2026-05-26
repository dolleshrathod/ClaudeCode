# Salesforce Object Relationship Creator

## Overview
Create Lookup, Master-Detail, Many-to-Many (Junction Object), or Hierarchical
relationships between Salesforce objects with proper configuration and deploy.

## Input Required
Ask the user for:
- **Relationship Type**: Lookup | Master-Detail | Many-to-Many | Self-Lookup | Hierarchical
- **Child Object API Name**: Where the relationship field lives
- **Parent Object API Name**: The object being referenced
- **Relationship Field Label**: (e.g., "Account")
- **Relationship Field Name**: API name without `__c` (e.g., "Account")
- **Relationship Name**: Used for SOQL child relationship (e.g., "Projects")
- **Required**: Yes/No (for Lookup only; Master-Detail is always required)
- **Delete Behavior** (Lookup only): SetNull | Restrict | Cascade
- **Write Requires Read on Master** (Master-Detail): Yes/No
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/objects/$CHILD_OBJECT_API_NAME/fields
```

### Step 2A — Create Lookup Relationship Field
`force-app/main/default/objects/$CHILD_OBJECT/fields/$FIELD_NAME__c.field-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>Lookup to $PARENT_OBJECT</description>
    <inlineHelpText>Select the related $PARENT_LABEL</inlineHelpText>

    <!-- LOOKUP RELATIONSHIP -->
    <type>Lookup</type>

    <!-- Parent Object Reference -->
    <referenceTo>$PARENT_OBJECT_API_NAME</referenceTo>

    <!-- Child Relationship Name (used in SOQL: Parent.RelationshipName__r) -->
    <relationshipName>$RELATIONSHIP_NAME</relationshipName>

    <!-- Relationship Label (shown on parent record) -->
    <relationshipLabel>$CHILD_PLURAL_LABEL</relationshipLabel>

    <!-- Required: true forces selection; false allows blank -->
    <required>false</required>

    <!-- Delete Behavior when parent is deleted -->
    <!-- SetNull: clears the field | Restrict: blocks delete | Cascade: not available for Lookup -->
    <deleteConstraint>SetNull</deleteConstraint>

    <!-- Track changes to this field -->
    <trackHistory>true</trackHistory>
    <trackFeedHistory>true</trackFeedHistory>
</CustomField>
```

### Step 2B — Create Master-Detail Relationship Field
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$FIELD_NAME__c</fullName>
    <label>$FIELD_LABEL</label>
    <description>Master-Detail relationship to $PARENT_OBJECT</description>

    <!-- MASTER-DETAIL RELATIONSHIP -->
    <type>MasterDetail</type>

    <!-- Parent Object (Master) -->
    <referenceTo>$PARENT_OBJECT_API_NAME</referenceTo>

    <!-- Child Relationship Name -->
    <relationshipName>$RELATIONSHIP_NAME</relationshipName>
    <relationshipLabel>$CHILD_PLURAL_LABEL</relationshipLabel>

    <!-- Required: always true for Master-Detail -->
    <required>true</required>

    <!-- Sharing: who can edit child records -->
    <!-- true = user needs Read on master to edit child -->
    <!-- false = user can edit child if they have object permissions -->
    <writeRequiresMasterRead>false</writeRequiresMasterRead>

    <!-- Reparenting: allow changing the parent -->
    <reparentableMasterDetail>false</reparentableMasterDetail>

    <trackHistory>true</trackHistory>
</CustomField>
```

### Step 2C — Many-to-Many (Junction Object Setup)
For M:M, create a Junction Object with TWO Master-Detail relationships.

#### Step 2C-1: Create Junction Object
```bash
mkdir -p force-app/main/default/objects/$JUNCTION_OBJECT__c/fields

# Create junction object metadata
cat > force-app/main/default/objects/$JUNCTION_OBJECT__c/$JUNCTION_OBJECT__c.object-meta.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>$JUNCTION_LABEL</label>
    <pluralLabel>$JUNCTION_PLURAL_LABEL</pluralLabel>
    <description>Junction object linking $OBJECT_A and $OBJECT_B</description>
    <nameField>
        <label>$JUNCTION_LABEL Name</label>
        <type>AutoNumber</type>
        <displayFormat>JN-{0000}</displayFormat>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>ControlledByParent</sharingModel>
    <enableReports>true</enableReports>
    <enableSearch>true</enableSearch>
    <enableBulkApi>true</enableBulkApi>
    <enableStreamingApi>true</enableStreamingApi>
</CustomObject>
EOF
```

#### Step 2C-2: First Master-Detail (to Object A)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$OBJECT_A__c</fullName>
    <label>$OBJECT_A_LABEL</label>
    <type>MasterDetail</type>
    <referenceTo>$OBJECT_A_API_NAME</referenceTo>
    <relationshipName>$JUNCTION_PLURAL</relationshipName>
    <relationshipLabel>$JUNCTION_PLURAL_LABEL</relationshipLabel>
    <required>true</required>
    <writeRequiresMasterRead>false</writeRequiresMasterRead>
    <reparentableMasterDetail>false</reparentableMasterDetail>
</CustomField>
```

#### Step 2C-3: Second Master-Detail (to Object B)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>$OBJECT_B__c</fullName>
    <label>$OBJECT_B_LABEL</label>
    <type>MasterDetail</type>
    <referenceTo>$OBJECT_B_API_NAME</referenceTo>
    <relationshipName>$JUNCTION_PLURAL</relationshipName>
    <relationshipLabel>$JUNCTION_PLURAL_LABEL</relationshipLabel>
    <required>true</required>
    <writeRequiresMasterRead>false</writeRequiresMasterRead>
    <reparentableMasterDetail>false</reparentableMasterDetail>
</CustomField>
```

### Step 2D — Self-Referential (Hierarchical) Lookup
```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Parent_$OBJECT_NAME__c</fullName>
    <label>Parent $OBJECT_LABEL</label>
    <type>Lookup</type>

    <!-- Reference back to SAME object -->
    <referenceTo>$SAME_OBJECT_API_NAME</referenceTo>
    <relationshipName>Child_$OBJECT_NAME_PLURAL</relationshipName>
    <relationshipLabel>Child $OBJECT_LABEL_PLURAL</relationshipLabel>
    <required>false</required>
    <deleteConstraint>Restrict</deleteConstraint>
</CustomField>
```

### Step 3 — Deploy Relationships

```bash
# For Lookup/Master-Detail on existing object:
# IMPORTANT: Deploy parent object first if it's custom

# 1. Deploy Parent Object (if custom)
sf project deploy start \
  --source-dir force-app/main/default/objects/$PARENT_OBJECT \
  --target-org $ORG_ALIAS \
  --wait 15

# 2. Deploy Child Object with relationship field
sf project deploy start \
  --source-dir force-app/main/default/objects/$CHILD_OBJECT \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# For Many-to-Many:
# 1. Deploy Object A
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_A \
  --target-org $ORG_ALIAS --wait 15

# 2. Deploy Object B  
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_B \
  --target-org $ORG_ALIAS --wait 15

# 3. Deploy Junction Object (LAST — depends on A and B)
sf project deploy start \
  --source-dir force-app/main/default/objects/$JUNCTION_OBJECT__c \
  --target-org $ORG_ALIAS --wait 15
```

### Step 4 — Verify Relationship
```bash
# Test with SOQL - Lookup from child to parent
sf data query \
  --query "SELECT Id, Name, $FIELD_NAME__r.Name FROM $CHILD_OBJECT LIMIT 5" \
  --target-org $ORG_ALIAS

# Test child relationship from parent (use relationship name)
sf data query \
  --query "SELECT Id, Name, (SELECT Id, Name FROM $RELATIONSHIP_NAME__r) FROM $PARENT_OBJECT LIMIT 5" \
  --target-org $ORG_ALIAS

# Open in Setup
sf org open \
  --path /lightning/setup/ObjectManager/$CHILD_OBJECT/FieldsAndRelationships/view \
  --target-org $ORG_ALIAS
```

---

## Relationship Comparison Table

| Feature | Lookup | Master-Detail | Many-to-Many |
|---------|--------|---------------|--------------|
| Required | Optional | Always Required | Always Required |
| Cascade Delete | No | Yes | Yes (via junction) |
| Roll-up Summary | No | Yes | No |
| Sharing | Independent | Controlled by Parent | Controlled by Parent |
| Reparenting | Yes | Configurable | No |
| Max per Object | 40 | 2 | — |

---

## Best Practices Checklist
- [ ] **Lookup vs Master-Detail**: Use MD when child can't exist without parent
- [ ] **Delete Constraint**: Default Lookup to `SetNull`; use `Restrict` for critical data
- [ ] **Relationship Name**: Use plural noun (e.g., "Projects" not "Project")
- [ ] **Junction Object Naming**: `ObjectA_ObjectB__c` (e.g., `Contact_Campaign__c`)
- [ ] **Deploy Order**: Always parent objects before child/junction objects
- [ ] **Roll-Up Summaries**: Plan these before choosing Lookup vs MD
- [ ] **Maximum Relationships**: Check 40 lookup / 2 MD limits per object
- [ ] **SOQL Subqueries**: Test relationship names work in SOQL after deploy
- [ ] **Sharing Model**: Junction objects should use `ControlledByParent` 
