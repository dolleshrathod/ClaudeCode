# Salesforce Custom Object & Tab Creator

## Overview
Create a Custom Salesforce Object with proper configuration, a Custom Tab,
and deploy everything to the target org following Salesforce best practices.

## Input Required
Ask the user for:
- **Object Label**: Singular label (e.g., "Project")
- **Object Plural Label**: Plural label (e.g., "Projects")
- **Object Name**: API name (auto-suggest, e.g., "Project")
- **Description**: What this object represents
- **Record Name Field**: Label for the Name field (e.g., "Project Name")
- **Name Field Type**: Text (auto-number format) or Text
- **Auto Number Format**: If auto-number (e.g., "PROJ-{0000}")
- **Features to Enable**: Activities, Chatter, Reports, Search, History Tracking, Bulk API, Streaming API, etc.
- **Sharing Model**: ReadWrite, Read, Private, ControlledByParent
- **Tab Style**: Icon for the custom tab (e.g., "Desk", "Building")
- **Target Org Alias**

---

## Steps to Execute

### Step 1 — Validate & Setup
```bash
sf --version
sf org list --json | jq '.result.nonScratchOrgs[] | select(.alias == "$ORG_ALIAS")'
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME__c
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME__c/fields
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME__c/listViews
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME__c/recordTypes
mkdir -p force-app/main/default/objects/$OBJECT_API_NAME__c/validationRules
mkdir -p force-app/main/default/tabs
```

### Step 2 — Create Custom Object Metadata
Create: `force-app/main/default/objects/$OBJECT_API_NAME__c/$OBJECT_API_NAME__c.object-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">

    <!-- ==============================
         BASIC CONFIGURATION
    ============================== -->
    <label>$OBJECT_LABEL</label>
    <pluralLabel>$OBJECT_PLURAL_LABEL</pluralLabel>
    <description>$OBJECT_DESCRIPTION</description>

    <!-- ==============================
         RECORD NAME FIELD
    ============================== -->
    <!-- Option A: Text Name Field -->
    <nameField>
        <label>$RECORD_NAME_LABEL</label>
        <type>Text</type>
    </nameField>

    <!-- Option B: Auto Number Name Field (use one or the other)
    <nameField>
        <label>$RECORD_NAME_LABEL</label>
        <displayFormat>$AUTO_NUMBER_FORMAT</displayFormat>
        <type>AutoNumber</type>
    </nameField>
    -->

    <!-- ==============================
         FEATURES & SETTINGS
    ============================== -->
    <allowInChatterGroups>true</allowInChatterGroups>
    <enableActivities>true</enableActivities>
    <enableBulkApi>true</enableBulkApi>
    <enableChangeDataCapture>false</enableChangeDataCapture>
    <enableDivisions>false</enableDivisions>
    <enableEnhancedLookup>true</enableEnhancedLookup>
    <enableFeeds>true</enableFeeds>           <!-- Chatter Feed -->
    <enableHistory>true</enableHistory>       <!-- Field History Tracking -->
    <enableLicensing>false</enableLicensing>
    <enableReports>true</enableReports>       <!-- Reports & Dashboards -->
    <enableSearch>true</enableSearch>         <!-- Global Search -->
    <enableSharing>true</enableSharing>
    <enableStreamingApi>true</enableStreamingApi>

    <!-- ==============================
         SHARING MODEL
         Options: ReadWrite | Read | Private | ControlledByParent
    ============================== -->
    <sharingModel>ReadWrite</sharingModel>
    <externalSharingModel>Private</externalSharingModel>

    <!-- ==============================
         DEPLOYMENT STATUS
    ============================== -->
    <deploymentStatus>Deployed</deploymentStatus>

    <!-- ==============================
         DEFAULT LIST VIEW
    ============================== -->
    <listViews>
        <fullName>All_$OBJECT_API_NAME</fullName>
        <filterScope>Everything</filterScope>
        <label>All $OBJECT_PLURAL_LABEL</label>
        <columns>NAME</columns>
        <columns>CREATED_DATE</columns>
        <columns>LAST_UPDATE</columns>
    </listViews>

    <!-- Search Layout -->
    <searchLayouts>
        <searchResultsAdditionalFields>CREATED_DATE</searchResultsAdditionalFields>
    </searchLayouts>

</CustomObject>
```

### Step 3 — Create Custom Tab Metadata
Create: `force-app/main/default/tabs/$OBJECT_API_NAME__c.tab-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomTab xmlns="http://soap.sforce.com/2006/04/metadata">
    <!-- Reference to the Custom Object -->
    <customObject>$OBJECT_API_NAME__c</customObject>
    
    <!-- Tab Visibility: DefaultOn | DefaultOff | Hidden -->
    <defaultPresentation>DefaultOn</defaultPresentation>
    
    <!-- Tab Icon — Standard Salesforce icons -->
    <!-- Reference: https://lightningdesignsystem.com/icons/ -->
    <motif>Custom62: Desk</motif>
    
    <!-- Description -->
    <description>Tab for $OBJECT_LABEL records</description>
</CustomTab>
```

### Step 4 — Add Object to Package (if using package.xml)
Update `manifest/package.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Package xmlns="http://soap.sforce.com/2006/04/metadata">
    <types>
        <members>$OBJECT_API_NAME__c</members>
        <name>CustomObject</name>
    </types>
    <types>
        <members>$OBJECT_API_NAME__c</members>
        <name>CustomTab</name>
    </types>
    <version>59.0</version>
</Package>
```

### Step 5 — Validate Metadata Locally
```bash
# Check XML validity
xmllint --noout force-app/main/default/objects/$OBJECT_API_NAME__c/$OBJECT_API_NAME__c.object-meta.xml
xmllint --noout force-app/main/default/tabs/$OBJECT_API_NAME__c.tab-meta.xml

# Validate against org (no deploy)
sf project deploy validate \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME__c \
  --target-org $ORG_ALIAS \
  --verbose
```

### Step 6 — Deploy to Org
```bash
# Deploy Object first
sf project deploy start \
  --source-dir force-app/main/default/objects/$OBJECT_API_NAME__c \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# Deploy Tab
sf project deploy start \
  --source-dir force-app/main/default/tabs/$OBJECT_API_NAME__c.tab-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 10 \
  --verbose

# Verify by retrieving back
sf project retrieve start \
  --metadata "CustomObject:$OBJECT_API_NAME__c" \
  --metadata "CustomTab:$OBJECT_API_NAME__c" \
  --target-org $ORG_ALIAS
```

### Step 7 — Open & Verify
```bash
sf org open \
  --path /lightning/setup/ObjectManager/$OBJECT_API_NAME__c/Details/view \
  --target-org $ORG_ALIAS
```

---

## Best Practices Checklist
- [ ] **`__c` Suffix**: Always used automatically by Salesforce for custom objects
- [ ] **Sharing Model**: Default to `Private` for sensitive data; `ReadWrite` for collaborative
- [ ] **Enable History Tracking**: Always enable — easy to turn off, hard to recover data without it
- [ ] **Enable Reports**: Always enable unless explicitly not needed
- [ ] **Plural Label**: Must be grammatically correct
- [ ] **Description**: Always add meaningful description for documentation
- [ ] **Deployment Status**: Set to `Deployed` not `InDevelopment` for production
- [ ] **External Sharing**: Set `externalSharingModel` to `Private` by default
- [ ] **Avoid Spaces in API Name**: Use underscores only
- [ ] **Auto-Number**: Use for records requiring unique identifiers (Cases, Tickets, etc.)

---

## Output Expected
1. ✅ Object folder structure created
2. ✅ Object metadata file created
3. ✅ Custom Tab created
4. ✅ Default List View configured
5. ✅ Deployed to `$ORG_ALIAS`
6. ✅ Object visible in Object Manager