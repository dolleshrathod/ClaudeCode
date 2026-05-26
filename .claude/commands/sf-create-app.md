# Salesforce Custom Lightning App Creator

## Overview
Create a fully configured Salesforce Custom Lightning App with navigation items,
branding, profiles, and deploy it to the target org.

## Input Required
Ask the user for the following before proceeding:
- **App Label**: Display name for the app (e.g., "Project Manager")
- **App Name**: API name (auto-suggest from label, e.g., "Project_Manager")
- **Description**: Brief description of the app's purpose
- **Navigation Style**: Standard or Console
- **Nav Items**: List of objects/tabs to include (e.g., Accounts, Contacts, Custom Objects)
- **Logo/Branding**: Use default or specify a custom logo (SVG/static resource)
- **Profiles**: Which profiles should have access (e.g., System Administrator, Custom Profile)
- **Target Org Alias**: Salesforce org alias for deployment

---

## Steps to Execute

### Step 1 — Validate Prerequisites
```bash
# Check Salesforce CLI is installed
sf --version

# Verify org authentication
sf org list

# Check project structure
ls -la force-app/main/default/
```

### Step 2 — Create Project Structure (if not exists)
```bash
# Create SFDX project if not initialized
sf project generate --name $PROJECT_NAME --template standard

# Ensure metadata folders exist
mkdir -p force-app/main/default/applications
mkdir -p force-app/main/default/tabs
mkdir -p force-app/main/default/staticresources
```

### Step 3 — Generate Lightning App Metadata
Create the file: `force-app/main/default/applications/$APP_NAME.app-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomApplication xmlns="http://soap.sforce.com/2006/04/metadata">
    <!-- App Display Label -->
    <label>$APP_LABEL</label>
    
    <!-- App Description -->
    <description>$APP_DESCRIPTION</description>
    
    <!-- Navigation Type: standard | console -->
    <navType>$NAV_TYPE</navType>
    
    <!-- UI Type: always Lightning -->
    <uiType>Lightning</uiType>
    
    <!-- Setup Experience: visible in App Manager -->
    <isNavAutoTempTabsDisabled>false</isNavAutoTempTabsDisabled>
    <isNavPersonalizationDisabled>false</isNavPersonalizationDisabled>
    <isNavTabPersistenceDisabled>false</isNavTabPersistenceDisabled>
    <isServiceCloudConsole>$IS_CONSOLE</isServiceCloudConsole>
    
    <!-- Navigation Items — add all tabs here -->
    <tabs>standard-home</tabs>
    <!-- ADD_TABS_HERE -->
    
    <!-- Logo — use static resource or standard -->
    <!-- <logoUrl>$LOGO_URL</logoUrl> -->
    
    <!-- Profile Access -->
    <profileActionOverrides>
        <!-- ADD_PROFILES_HERE -->
    </profileActionOverrides>
    
    <!-- Utility Bar (optional) -->
    <!-- 
    <utilityBar>
        <utilityBarItems>
            <name>history</name>
            <itemType>standard__component</itemType>
            <label>History</label>
            <startOpenLoaded>false</startOpenLoaded>
        </utilityBarItems>
    </utilityBar>
    -->
</CustomApplication>
```

### Step 4 — Generate App Manager Permission File
Create: `force-app/main/default/profiles/$PROFILE_NAME.profile-meta.xml` (update existing)

Or create a Permission Set for the app:
`force-app/main/default/permissionsets/$APP_NAME_Access.permissionset-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<PermissionSet xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>$APP_LABEL Access</label>
    <description>Grants access to $APP_LABEL application</description>
    <hasActivationRequired>false</hasActivationRequired>
    <applicationVisibilities>
        <application>$APP_NAME</application>
        <visible>true</visible>
    </applicationVisibilities>
</PermissionSet>
```

### Step 5 — Validate Metadata
```bash
# Validate XML structure
sf project validate --source-dir force-app/main/default/applications/ \
  --target-org $ORG_ALIAS

# Run a dry-run deploy to check for errors
sf project deploy start \
  --source-dir force-app/main/default/applications/ \
  --target-org $ORG_ALIAS \
  --dry-run \
  --ignore-warnings
```

### Step 6 — Deploy to Org
```bash
# Deploy the Lightning App
sf project deploy start \
  --source-dir force-app/main/default/applications/$APP_NAME.app-meta.xml \
  --target-org $ORG_ALIAS \
  --wait 10 \
  --verbose

# Deploy Permission Set (if created)
sf project deploy start \
  --source-dir force-app/main/default/permissionsets/ \
  --target-org $ORG_ALIAS \
  --wait 10

# Assign Permission Set to current user (optional)
sf org assign permset \
  --name $APP_NAME_Access \
  --target-org $ORG_ALIAS
```

### Step 7 — Verify Deployment
```bash
# Open the org and navigate to the app
sf org open --target-org $ORG_ALIAS

# Verify via CLI
sf project retrieve start \
  --metadata "CustomApplication:$APP_NAME" \
  --target-org $ORG_ALIAS
```

---

## Best Practices Checklist
- [ ] **Naming Convention**: Use PascalCase for App API names; avoid spaces
- [ ] **Namespace Awareness**: Prefix with namespace if managed package
- [ ] **Console vs Standard**: Use Console navigation for service/case management
- [ ] **Permission Sets over Profiles**: Grant access via Permission Sets, not Profiles
- [ ] **Utility Bar**: Add History, Softphone only when needed
- [ ] **Static Resources**: Store logos in Static Resources, not external URLs
- [ ] **Tab Order**: Order tabs by most-used first for UX
- [ ] **Version Control**: Always commit metadata before deploying
- [ ] **Sandbox First**: Always deploy to Sandbox before Production
- [ ] **No Hardcoded IDs**: Never hardcode Salesforce record IDs in metadata

---

## Common Errors & Fixes
| Error | Fix |
|-------|-----|
| `Dependent class is invalid` | Deploy dependent metadata first |
| `Tab not found` | Create custom tab before referencing in app |
| `Profile not found` | Ensure profile name matches exactly |
| `Invalid logo URL` | Use Static Resource path instead of external URL |

---

## Output Expected
After successful execution:
1. ✅ App metadata file created locally
2. ✅ Permission Set created
3. ✅ Deployed to `$ORG_ALIAS`
4. ✅ App visible in App Launcher
5. ✅ Confirmation URL printed