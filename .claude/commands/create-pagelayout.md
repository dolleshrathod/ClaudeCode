Create a Salesforce Page Layout metadata file for a specific Record Type in this SFDX project, and assign it in the Admin profile.

Arguments provided: $ARGUMENTS

Parse the arguments in this order:
1. ObjectAPIName — the Salesforce object API name (e.g. Candidate__c)
2. RecordTypeDeveloperName — the developer name of the record type (e.g. Experienced)

---

## Step 1 — Validate the object

Check that the directory `force-app/main/default/objects/<ObjectAPIName>/` exists.
If it does NOT exist, list all folder names inside `force-app/main/default/objects/` and stop with:
"Object '<ObjectAPIName>' not found. Available objects: ..."

---

## Step 2 — Validate the record type

Check that the file `force-app/main/default/objects/<ObjectAPIName>/recordTypes/<RecordTypeDeveloperName>.recordType-meta.xml` exists.
If it does NOT exist, list all `.recordType-meta.xml` files under that object's `recordTypes/` folder and stop with:
"Record type '<RecordTypeDeveloperName>' not found on <ObjectAPIName>. Existing record types: ..."

---

## Step 3 — Read the record type label

Read the file `force-app/main/default/objects/<ObjectAPIName>/recordTypes/<RecordTypeDeveloperName>.recordType-meta.xml`.
Extract the value inside the `<label>` tag. Call this value **RecordTypeLabel**.

---

## Step 4 — Discover all custom fields

List all `*.field-meta.xml` files inside `force-app/main/default/objects/<ObjectAPIName>/fields/`.
For each file, read the `<fullName>` value from the XML. Collect these into a list called **CustomFields**.
Split **CustomFields** into two halves evenly (first half → column 1, second half → column 2).

---

## Step 5 — Write the layout file

Create the file at:
`force-app/main/default/layouts/<ObjectAPIName>-<RecordTypeLabel> Layout.layout-meta.xml`

Use this exact XML structure:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Layout xmlns="http://soap.sforce.com/2006/04/metadata">
    <layoutSections>
        <customLabel>false</customLabel>
        <detailHeading>false</detailHeading>
        <editHeading>true</editHeading>
        <label>Information</label>
        <layoutColumns>
            <layoutItems>
                <behavior>Readonly</behavior>
                <field>Name</field>
            </layoutItems>
            <!-- One <layoutItems> block per field in first half of CustomFields, behavior Edit -->
        </layoutColumns>
        <layoutColumns>
            <!-- One <layoutItems> block per field in second half of CustomFields, behavior Edit -->
        </layoutColumns>
        <style>TwoColumnsTopToBottom</style>
    </layoutSections>
    <layoutSections>
        <customLabel>false</customLabel>
        <detailHeading>false</detailHeading>
        <editHeading>true</editHeading>
        <label>System Information</label>
        <layoutColumns>
            <layoutItems>
                <behavior>Readonly</behavior>
                <field>CreatedById</field>
            </layoutItems>
        </layoutColumns>
        <layoutColumns>
            <layoutItems>
                <behavior>Readonly</behavior>
                <field>LastModifiedById</field>
            </layoutItems>
        </layoutColumns>
        <style>TwoColumnsTopToBottom</style>
    </layoutSections>
    <layoutSections>
        <customLabel>true</customLabel>
        <detailHeading>false</detailHeading>
        <editHeading>true</editHeading>
        <label>Custom Links</label>
        <layoutColumns/>
        <layoutColumns/>
        <layoutColumns/>
        <style>CustomLinks</style>
    </layoutSections>
    <relatedLists>
        <fields>TASK.SUBJECT</fields>
        <fields>TASK.WHO_NAME</fields>
        <fields>ACTIVITY.TASK</fields>
        <fields>TASK.DUE_DATE</fields>
        <fields>TASK.STATUS</fields>
        <fields>TASK.PRIORITY</fields>
        <fields>CORE.USERS.FULL_NAME</fields>
        <relatedList>RelatedActivityList</relatedList>
    </relatedLists>
    <relatedLists>
        <fields>TASK.SUBJECT</fields>
        <fields>TASK.WHO_NAME</fields>
        <fields>ACTIVITY.TASK</fields>
        <fields>TASK.DUE_DATE</fields>
        <fields>CORE.USERS.FULL_NAME</fields>
        <fields>TASK.LAST_UPDATE</fields>
        <relatedList>RelatedHistoryList</relatedList>
    </relatedLists>
    <showEmailCheckbox>false</showEmailCheckbox>
    <showHighlightsPanel>false</showHighlightsPanel>
    <showInteractionLogPanel>false</showInteractionLogPanel>
    <showRunAssignmentRulesCheckbox>false</showRunAssignmentRulesCheckbox>
    <showSubmitAndAttachButton>false</showSubmitAndAttachButton>
    <summaryLayout>
        <masterLabel>00h000000000000</masterLabel>
        <sizeX>4</sizeX>
        <sizeY>0</sizeY>
        <summaryLayoutStyle>Default</summaryLayoutStyle>
    </summaryLayout>
</Layout>
```

Fill in the actual `<layoutItems>` blocks for each custom field discovered in Step 4. Every custom field gets `<behavior>Edit</behavior>`.

---

## Step 6 — Update the Admin profile

Check if `force-app/main/default/profiles/Admin.profile-meta.xml` exists.

**If the file does NOT exist**, create the `force-app/main/default/profiles/` directory and create the file with this content:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Profile xmlns="http://soap.sforce.com/2006/04/metadata">
    <layoutAssignments>
        <layout><ObjectAPIName>-<RecordTypeLabel> Layout</layout>
        <recordType><ObjectAPIName>.<RecordTypeDeveloperName></recordType>
    </layoutAssignments>
</Profile>
```

**If the file already exists**, read it and insert a new `<layoutAssignments>` block before the closing `</Profile>` tag:

```xml
    <layoutAssignments>
        <layout><ObjectAPIName>-<RecordTypeLabel> Layout</layout>
        <recordType><ObjectAPIName>.<RecordTypeDeveloperName></recordType>
    </layoutAssignments>
```

Replace `<ObjectAPIName>`, `<RecordTypeLabel>`, and `<RecordTypeDeveloperName>` with the actual values.

---

## Step 7 — Confirm success

Report:
1. Layout created: `force-app/main/default/layouts/<ObjectAPIName>-<RecordTypeLabel> Layout.layout-meta.xml`
2. Profile updated: `force-app/main/default/profiles/Admin.profile-meta.xml`

Remind the user they can deploy with:
`sf project deploy start --target-org <alias>`
