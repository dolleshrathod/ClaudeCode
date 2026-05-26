Create a Salesforce Record Type metadata file for this SFDX project.

Arguments provided: $ARGUMENTS

Parse the arguments in this order:
1. ObjectAPIName — the Salesforce object API name (e.g. Candidate__c)
2. DeveloperName — the record type developer name, no spaces (e.g. Internal_Hire)
3. Label — display label, may be quoted (e.g. "Internal Hire")
4. Description — description text, may be quoted (e.g. "For internal employees")
5. Active — true or false (optional, default: true)

Steps to execute:

**Step 1 — Validate the object exists.**
Check that the directory `force-app/main/default/objects/<ObjectAPIName>/` exists.
If it does NOT exist, list all folders inside `force-app/main/default/objects/` and stop with an error message like:
"Object '<ObjectAPIName>' not found. Available objects: ..."

**Step 2 — Create the recordTypes directory if needed.**
Ensure `force-app/main/default/objects/<ObjectAPIName>/recordTypes/` exists. Create it if missing.

**Step 3 — Write the record type metadata file.**
Create the file at:
`force-app/main/default/objects/<ObjectAPIName>/recordTypes/<DeveloperName>.recordType-meta.xml`

Use this exact XML structure (Salesforce Metadata API v66.0):
```xml
<?xml version="1.0" encoding="UTF-8"?>
<RecordType xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>DeveloperName</fullName>
    <active>true_or_false</active>
    <description>Description text here</description>
    <label>Label text here</label>
</RecordType>
```

**Step 4 — Confirm success.**
Report the full relative path of the file created, e.g.:
"Record type created: force-app/main/default/objects/Candidate__c/recordTypes/Internal_Hire.recordType-meta.xml"

Also remind the user they can deploy it with:
`sf project deploy start --target-org <alias>`
