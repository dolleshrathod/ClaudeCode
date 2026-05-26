
# Salesforce Lightning Flow Creator

## Overview
Create Lightning Flows — Salesforce's declarative automation engine. Flows replace
Workflow Rules and Process Builder and can query, create, update, and delete records,
call Apex, send emails, and display screens to users.

**Five flow types — pick the right one:**

| Type | Triggered By | User-Facing | Best For |
|---|---|---|---|
| **Screen Flow** | User clicks a button/tab | Yes | Guided data entry, multi-step wizards |
| **Record-Triggered** | Record save (create/update/delete) | No | Auto field updates, cross-object writes |
| **Scheduled** | Date/time schedule | No | Nightly batch jobs, deadline reminders |
| **Autolaunched** | Apex, REST API, or another flow | No | Reusable logic, subflows |
| **Platform Event** | Platform Event published | No | Event-driven integrations |

> Flows live in `force-app/main/default/flows/` — one file per flow.
> All flows must be **activated in Setup** after deployment.

---

## Phase 1 — Ask Flow Type First

Before collecting any other inputs, ask:

> **"Which type of flow do you want to create?"**
> 1. Screen Flow
> 2. Record-Triggered Flow
> 3. Scheduled-Triggered Flow
> 4. Autolaunched Flow (No Trigger)
> 5. Platform Event-Triggered Flow

Then proceed to Phase 2 for the type-specific inputs below.

---

## Phase 2 — Type-Specific Input Required

### Common inputs (all flow types)
- **Flow API Name**: No spaces (e.g., `Update_Candidate_On_Offer_Accepted`)
- **Flow Label**: Display name in Setup
- **Description**: What the flow does and when it runs
- **Target Org Alias**

---

### Screen Flow additional inputs
- **Screen titles**: Label for each screen step
- **Input fields**: What data to collect from the user (field type, label, required?)
- **Post-screen action**: Create a new record? Update an existing record?
- **Target object**: Which object to create/update after the screen

---

### Record-Triggered Flow additional inputs
- **Object API Name**: Which object triggers the flow (e.g., `Offer__c`)
- **Trigger event**: `Create` / `Update` / `Create and Update` / `Delete`
- **Run timing**: `Before Save` (same-record updates, no DML) or `After Save` (cross-object updates, with DML)
- **Entry condition**: Field + operator + value that must be true for flow to run (e.g., `Status__c equals Accepted`)
- **Only when changed**: Should entry condition only fire when the field *changes* to that value?
- **Action**: What should the flow do? (update field, look up related record, create record, call subflow)

---

### Scheduled-Triggered Flow additional inputs
- **Object API Name** *(optional)*: Object whose records the flow will process
- **Record filter conditions**: Which records to include (e.g., `Status__c = Scheduled AND Interview_Date__c < TODAY`)
- **Frequency**: `Once` / `Daily` / `Weekly`
- **Start date and time**: When the schedule begins

---

### Autolaunched Flow additional inputs
- **Input variables**: Name, data type (Text/Number/Boolean/Record/Collection), required?
- **Output variables**: Name, data type
- **Invocation method**: Apex (`Flow.Interview`), REST API (`/services/data/vXX/actions/custom/flow/`), or another flow (subflow element)

---

### Platform Event-Triggered Flow additional inputs
- **Platform Event API Name**: Must end in `__e` (e.g., `HR_Notification__e`)
- **Event fields to use**: Which fields on the event payload to read
- **Action to take**: Create record, update record, call Apex action

---

## Steps to Execute

### Step 1 — Setup
```bash
mkdir -p force-app/main/default/flows
```

---

### Step 2 — Template A: Record-Triggered Flow (After Save)

**Concrete example:** When `Offer__c.Status__c` changes to `"Accepted"`, look up the related `Candidate__c` and update its `Status__c` to `"Hired"`.

`force-app/main/default/flows/Update_Candidate_On_Offer_Accepted.flow-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Flow xmlns="http://soap.sforce.com/2006/04/metadata">

    <!-- ============================================================
         FLOW METADATA
    ============================================================ -->
    <apiVersion>66.0</apiVersion>
    <label>Update Candidate On Offer Accepted</label>
    <description>When an Offer is marked Accepted, updates the linked Candidate status to Hired.</description>

    <!--
        processType options:
          AutoLaunchedFlow — Record-Triggered, Scheduled, Autolaunched, Platform Event
          Flow            — Screen Flow
    -->
    <processType>AutoLaunchedFlow</processType>

    <!--
        triggerType options:
          RecordAfterSave  — runs after the record is committed (can DML other objects)
          RecordBeforeSave — runs before commit (update $Record fields, no DML)
          Scheduled        — runs on a time schedule
          PlatformEvent    — runs when a platform event fires
    -->
    <triggerType>RecordAfterSave</triggerType>

    <!-- Object that triggers this flow -->
    <object>Offer__c</object>

    <!--
        recordTriggerType options:
          Create          — new records only
          Update          — edited records only
          CreateAndUpdate — both
          Delete          — deleted records only
    -->
    <recordTriggerType>Update</recordTriggerType>

    <!-- ============================================================
         ENTRY CONDITION
         Flow only runs when Status__c changes TO "Accepted"
    ============================================================ -->
    <triggerOrder>1</triggerOrder>
    <filterLogic>and</filterLogic>
    <filters>
        <field>Status__c</field>
        <operator>EqualTo</operator>
        <value>
            <stringValue>Accepted</stringValue>
        </value>
    </filters>

    <!-- ============================================================
         VARIABLES
         $Record — the Offer__c record that triggered the flow (read-only in After Save)
         Define variables to hold data between elements.
    ============================================================ -->
    <variables>
        <name>varCandidateId</name>
        <dataType>String</dataType>
        <isCollection>false</isCollection>
        <isInput>false</isInput>
        <isOutput>false</isOutput>
    </variables>

    <!-- ============================================================
         START ELEMENT
         Entry point — references the first element to run.
    ============================================================ -->
    <start>
        <locationX>176</locationX>
        <locationY>48</locationY>
        <connector>
            <targetReference>Get_Candidate</targetReference>
        </connector>
        <filterLogic>and</filterLogic>
        <filters>
            <field>Status__c</field>
            <operator>EqualTo</operator>
            <value>
                <stringValue>Accepted</stringValue>
            </value>
        </filters>
        <object>Offer__c</object>
        <recordTriggerType>Update</recordTriggerType>
        <triggerType>RecordAfterSave</triggerType>
    </start>

    <!-- ============================================================
         RECORD LOOKUP — Get the related Candidate__c record
    ============================================================ -->
    <recordLookups>
        <name>Get_Candidate</name>
        <label>Get Candidate</label>
        <locationX>176</locationX>
        <locationY>168</locationY>
        <connector>
            <targetReference>Update_Candidate_Status</targetReference>
        </connector>
        <faultConnector>
            <targetReference>Fault_Handler</targetReference>
        </faultConnector>
        <filterLogic>and</filterLogic>
        <filters>
            <field>Id</field>
            <operator>EqualTo</operator>
            <value>
                <elementReference>$Record.Candidate__c</elementReference>
            </value>
        </filters>
        <getFirstRecordOnly>true</getFirstRecordOnly>
        <object>Candidate__c</object>
        <outputReference>varCandidateRecord</outputReference>
        <queriedFields>Id</queriedFields>
        <queriedFields>Status__c</queriedFields>
        <storeOutputAutomatically>true</storeOutputAutomatically>
    </recordLookups>

    <!-- ============================================================
         RECORD UPDATE — Set Candidate Status to Hired
    ============================================================ -->
    <recordUpdates>
        <name>Update_Candidate_Status</name>
        <label>Update Candidate Status to Hired</label>
        <locationX>176</locationX>
        <locationY>288</locationY>
        <faultConnector>
            <targetReference>Fault_Handler</targetReference>
        </faultConnector>
        <filterLogic>and</filterLogic>
        <filters>
            <field>Id</field>
            <operator>EqualTo</operator>
            <value>
                <elementReference>$Record.Candidate__c</elementReference>
            </value>
        </filters>
        <inputAssignments>
            <field>Status__c</field>
            <value>
                <stringValue>Hired</stringValue>
            </value>
        </inputAssignments>
        <object>Candidate__c</object>
    </recordUpdates>

    <!-- ============================================================
         FAULT HANDLER — always include on DML elements
    ============================================================ -->
    <recordUpdates>
        <name>Fault_Handler</name>
        <label>Log Fault</label>
        <locationX>400</locationX>
        <locationY>288</locationY>
        <!-- In production: send email alert or create a log record -->
        <!-- Minimal stub: flow ends gracefully without crashing -->
    </recordUpdates>

    <status>Active</status>

</Flow>
```

---

### Step 3 — Template B: Screen Flow

**Concrete example:** "New Employee Onboarding" — a button-triggered wizard that collects Department and Joining Date, then creates an `Employee__c` record.

`force-app/main/default/flows/New_Employee_Onboarding.flow-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Flow xmlns="http://soap.sforce.com/2006/04/metadata">

    <apiVersion>66.0</apiVersion>
    <label>New Employee Onboarding</label>
    <description>Guided wizard to collect onboarding details and create an Employee record.</description>
    <processType>Flow</processType>  <!-- Screen Flows use processType = Flow -->

    <!-- ============================================================
         VARIABLES — hold values entered on screens
    ============================================================ -->
    <variables>
        <name>varCandidateId</name>
        <dataType>String</dataType>
        <isCollection>false</isCollection>
        <isInput>true</isInput>   <!-- passed in from the button/Quick Action -->
        <isOutput>false</isOutput>
    </variables>

    <variables>
        <name>varDepartment</name>
        <dataType>String</dataType>
        <isCollection>false</isCollection>
        <isInput>false</isInput>
        <isOutput>false</isOutput>
    </variables>

    <variables>
        <name>varJoiningDate</name>
        <dataType>Date</dataType>
        <isCollection>false</isCollection>
        <isInput>false</isInput>
        <isOutput>false</isOutput>
    </variables>

    <!-- ============================================================
         START
    ============================================================ -->
    <start>
        <locationX>176</locationX>
        <locationY>48</locationY>
        <connector>
            <targetReference>Screen_Onboarding_Details</targetReference>
        </connector>
    </start>

    <!-- ============================================================
         SCREEN — collect Department and Joining Date
    ============================================================ -->
    <screens>
        <name>Screen_Onboarding_Details</name>
        <label>Employee Onboarding Details</label>
        <locationX>176</locationX>
        <locationY>168</locationY>
        <allowBack>false</allowBack>
        <allowFinish>true</allowFinish>
        <allowPause>false</allowPause>
        <connector>
            <targetReference>Create_Employee_Record</targetReference>
        </connector>

        <!-- Text input: Department -->
        <fields>
            <name>inp_Department</name>
            <dataType>String</dataType>
            <fieldText>Department</fieldText>
            <fieldType>InputField</fieldType>
            <isRequired>true</isRequired>
            <outputVariable>varDepartment</outputVariable>
        </fields>

        <!-- Date input: Joining Date -->
        <fields>
            <name>inp_JoiningDate</name>
            <dataType>Date</dataType>
            <fieldText>Joining Date</fieldText>
            <fieldType>InputField</fieldType>
            <isRequired>true</isRequired>
            <outputVariable>varJoiningDate</outputVariable>
        </fields>

    </screens>

    <!-- ============================================================
         RECORD CREATE — create the Employee__c record
    ============================================================ -->
    <recordCreates>
        <name>Create_Employee_Record</name>
        <label>Create Employee Record</label>
        <locationX>176</locationX>
        <locationY>288</locationY>
        <faultConnector>
            <targetReference>Screen_Error</targetReference>
        </faultConnector>
        <inputAssignments>
            <field>Candidate__c</field>
            <value>
                <elementReference>varCandidateId</elementReference>
            </value>
        </inputAssignments>
        <inputAssignments>
            <field>Department__c</field>
            <value>
                <elementReference>varDepartment</elementReference>
            </value>
        </inputAssignments>
        <inputAssignments>
            <field>Joining_Date__c</field>
            <value>
                <elementReference>varJoiningDate</elementReference>
            </value>
        </inputAssignments>
        <inputAssignments>
            <field>Status__c</field>
            <value>
                <stringValue>Active</stringValue>
            </value>
        </inputAssignments>
        <object>Employee__c</object>
        <storeOutputAutomatically>true</storeOutputAutomatically>
    </recordCreates>

    <!-- Error screen shown if record creation fails -->
    <screens>
        <name>Screen_Error</name>
        <label>Error</label>
        <locationX>400</locationX>
        <locationY>288</locationY>
        <allowBack>false</allowBack>
        <allowFinish>true</allowFinish>
        <allowPause>false</allowPause>
        <fields>
            <name>lbl_Error</name>
            <fieldText>An error occurred while creating the employee record. Please contact your administrator.</fieldText>
            <fieldType>DisplayText</fieldType>
        </fields>
    </screens>

    <status>Active</status>

</Flow>
```

---

### Step 4 — Template C: Scheduled-Triggered Flow

**Concrete example:** Daily job that finds `Interview__c` records where `Status__c = "Scheduled"` and `Interview_Date__c` is before today, then updates them to `"No Show"`.

`force-app/main/default/flows/Mark_Overdue_Interviews_No_Show.flow-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Flow xmlns="http://soap.sforce.com/2006/04/metadata">

    <apiVersion>66.0</apiVersion>
    <label>Mark Overdue Interviews No Show</label>
    <description>Runs daily. Finds interviews that were scheduled in the past and still marked Scheduled — updates them to No Show.</description>
    <processType>AutoLaunchedFlow</processType>
    <triggerType>Scheduled</triggerType>

    <!-- ============================================================
         SCHEDULE — when and how often this flow runs
    ============================================================ -->
    <schedules>
        <frequency>Daily</frequency>
        <!-- frequency options: Once | Daily | Weekly -->
        <startDate>2025-01-01</startDate>
        <startTime>02:00:00.000Z</startTime>  <!-- 2 AM UTC -->
    </schedules>

    <!-- ============================================================
         SCHEDULED PATHS — defines which records to process
    ============================================================ -->
    <start>
        <locationX>176</locationX>
        <locationY>48</locationY>
        <connector>
            <targetReference>Update_Overdue_Interviews</targetReference>
        </connector>
        <filterLogic>and</filterLogic>
        <filters>
            <field>Status__c</field>
            <operator>EqualTo</operator>
            <value>
                <stringValue>Scheduled</stringValue>
            </value>
        </filters>
        <filters>
            <field>Interview_Date__c</field>
            <operator>LessThan</operator>
            <value>
                <elementReference>$Flow.CurrentDate</elementReference>
            </value>
        </filters>
        <object>Interview__c</object>
        <triggerType>Scheduled</triggerType>
        <schedule>
            <frequency>Daily</frequency>
            <startDate>2025-01-01</startDate>
            <startTime>02:00:00.000Z</startTime>
        </schedule>
    </start>

    <!-- ============================================================
         RECORD UPDATE — bulk update all matching interviews
         Scheduled flows automatically loop over all matching records.
    ============================================================ -->
    <recordUpdates>
        <name>Update_Overdue_Interviews</name>
        <label>Mark As No Show</label>
        <locationX>176</locationX>
        <locationY>168</locationY>
        <faultConnector>
            <targetReference>Fault_Handler</targetReference>
        </faultConnector>
        <inputAssignments>
            <field>Status__c</field>
            <value>
                <stringValue>No Show</stringValue>
            </value>
        </inputAssignments>
        <inputReference>$Record</inputReference>
    </recordUpdates>

    <recordUpdates>
        <name>Fault_Handler</name>
        <label>Fault Handler</label>
        <locationX>400</locationX>
        <locationY>168</locationY>
    </recordUpdates>

    <status>Active</status>

</Flow>
```

---

### Step 5 — Template D: Autolaunched Flow (No Trigger)

**Concrete example:** Reusable subflow that accepts a `Candidate__c` Id as input and sets its `Status__c` to `"Hired"`. Callable from Apex or other flows.

`force-app/main/default/flows/Set_Candidate_As_Hired.flow-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Flow xmlns="http://soap.sforce.com/2006/04/metadata">

    <apiVersion>66.0</apiVersion>
    <label>Set Candidate As Hired</label>
    <description>Reusable subflow. Accepts a Candidate Id, updates Status to Hired. Call from Apex or as a subflow element in other flows.</description>
    <processType>AutoLaunchedFlow</processType>
    <!-- No triggerType — this flow has no trigger; it is invoked explicitly -->

    <!-- ============================================================
         INPUT VARIABLES — passed in by the caller
    ============================================================ -->
    <variables>
        <name>inputCandidateId</name>
        <dataType>String</dataType>
        <isCollection>false</isCollection>
        <isInput>true</isInput>   <!-- exposed to Apex / parent flow -->
        <isOutput>false</isOutput>
        <description>Salesforce Id of the Candidate__c to update</description>
    </variables>

    <!-- ============================================================
         OUTPUT VARIABLES — returned to the caller
    ============================================================ -->
    <variables>
        <name>outputSuccess</name>
        <dataType>Boolean</dataType>
        <isCollection>false</isCollection>
        <isInput>false</isInput>
        <isOutput>true</isOutput>  <!-- caller can read this result -->
        <value>
            <booleanValue>false</booleanValue>
        </value>
    </variables>

    <start>
        <locationX>176</locationX>
        <locationY>48</locationY>
        <connector>
            <targetReference>Update_Candidate</targetReference>
        </connector>
    </start>

    <!-- ============================================================
         RECORD UPDATE — update the Candidate
    ============================================================ -->
    <recordUpdates>
        <name>Update_Candidate</name>
        <label>Set Candidate Status to Hired</label>
        <locationX>176</locationX>
        <locationY>168</locationY>
        <connector>
            <targetReference>Set_Success_True</targetReference>
        </connector>
        <faultConnector>
            <targetReference>Fault_Handler</targetReference>
        </faultConnector>
        <filterLogic>and</filterLogic>
        <filters>
            <field>Id</field>
            <operator>EqualTo</operator>
            <value>
                <elementReference>inputCandidateId</elementReference>
            </value>
        </filters>
        <inputAssignments>
            <field>Status__c</field>
            <value>
                <stringValue>Hired</stringValue>
            </value>
        </inputAssignments>
        <object>Candidate__c</object>
    </recordUpdates>

    <!-- ASSIGNMENT — set output flag to true on success -->
    <assignments>
        <name>Set_Success_True</name>
        <label>Set Success = True</label>
        <locationX>176</locationX>
        <locationY>288</locationY>
        <assignmentItems>
            <assignToReference>outputSuccess</assignToReference>
            <operator>Assign</operator>
            <value>
                <booleanValue>true</booleanValue>
            </value>
        </assignmentItems>
    </assignments>

    <assignments>
        <name>Fault_Handler</name>
        <label>Fault Handler</label>
        <locationX>400</locationX>
        <locationY>168</locationY>
        <!-- outputSuccess stays false — caller checks this -->
    </assignments>

    <status>Active</status>

</Flow>
```

**Calling this flow from Apex:**
```apex
Map<String, Object> inputs = new Map<String, Object>{
    'inputCandidateId' => candidateId
};
Flow.Interview.start('Set_Candidate_As_Hired', inputs);
```

---

### Step 6 — Template E: Platform Event-Triggered Flow

**Concrete example:** Listens for `HR_Notification__e` platform events. When one fires with `Event_Type__c = "New_Hire"`, creates an `Employee__c` record using data from the event payload.

`force-app/main/default/flows/Handle_New_Hire_Event.flow-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Flow xmlns="http://soap.sforce.com/2006/04/metadata">

    <apiVersion>66.0</apiVersion>
    <label>Handle New Hire Platform Event</label>
    <description>Triggered by HR_Notification__e platform events. Creates an Employee record when a New_Hire event fires.</description>
    <processType>AutoLaunchedFlow</processType>
    <triggerType>PlatformEvent</triggerType>

    <!-- ============================================================
         PLATFORM EVENT OBJECT
         Must end in __e. The flow receives $Record = the event payload.
    ============================================================ -->
    <object>HR_Notification__e</object>

    <start>
        <locationX>176</locationX>
        <locationY>48</locationY>
        <connector>
            <targetReference>Check_Event_Type</targetReference>
        </connector>
        <object>HR_Notification__e</object>
        <triggerType>PlatformEvent</triggerType>
    </start>

    <!-- ============================================================
         DECISION — only act on New_Hire events
    ============================================================ -->
    <decisions>
        <name>Check_Event_Type</name>
        <label>Is New Hire Event?</label>
        <locationX>176</locationX>
        <locationY>168</locationY>
        <defaultConnectorLabel>Other Event Type</defaultConnectorLabel>
        <rules>
            <name>Is_New_Hire</name>
            <conditionLogic>and</conditionLogic>
            <conditions>
                <leftValueReference>$Record.Event_Type__c</leftValueReference>
                <operator>EqualTo</operator>
                <rightValue>
                    <stringValue>New_Hire</stringValue>
                </rightValue>
            </conditions>
            <connector>
                <targetReference>Create_Employee_From_Event</targetReference>
            </connector>
            <label>Yes — New Hire</label>
        </rules>
    </decisions>

    <!-- ============================================================
         RECORD CREATE — create Employee from event fields
    ============================================================ -->
    <recordCreates>
        <name>Create_Employee_From_Event</name>
        <label>Create Employee Record</label>
        <locationX>176</locationX>
        <locationY>288</locationY>
        <faultConnector>
            <targetReference>Fault_Handler</targetReference>
        </faultConnector>
        <inputAssignments>
            <field>Candidate__c</field>
            <value>
                <elementReference>$Record.Candidate_Id__c</elementReference>
            </value>
        </inputAssignments>
        <inputAssignments>
            <field>Department__c</field>
            <value>
                <elementReference>$Record.Department__c</elementReference>
            </value>
        </inputAssignments>
        <inputAssignments>
            <field>Status__c</field>
            <value>
                <stringValue>Active</stringValue>
            </value>
        </inputAssignments>
        <object>Employee__c</object>
        <storeOutputAutomatically>true</storeOutputAutomatically>
    </recordCreates>

    <recordCreates>
        <name>Fault_Handler</name>
        <label>Fault Handler</label>
        <locationX>400</locationX>
        <locationY>288</locationY>
    </recordCreates>

    <status>Active</status>

</Flow>
```

---

### Step 7 — Deploy

```bash
# Deploy a single flow
sf project deploy start \
  --source-dir "force-app/main/default/flows/$FLOW_API_NAME.flow-meta.xml" \
  --target-org $ORG_ALIAS \
  --wait 15 \
  --verbose

# Deploy all flows
sf project deploy start \
  --source-dir force-app/main/default/flows \
  --target-org $ORG_ALIAS \
  --wait 15
```

### Step 8 — Activate the Flow

> **Deployment does NOT activate a flow.** After deploying, activate via Setup.

```bash
# Open org Setup — navigate to: Setup → Flows → find your flow → click Activate
sf org open --target-org $ORG_ALIAS
# Then: Setup (gear icon) → Flows → search by label → click the flow → Activate button
```

### Step 9 — Verify

```bash
# Retrieve to confirm deployment
sf project retrieve start \
  --metadata "Flow:$FLOW_API_NAME" \
  --target-org $ORG_ALIAS

# In Setup: Flows → confirm Status = Active, API Name is correct
```

---

## Key Flow XML Elements Reference

| Element | Purpose | Used In |
|---|---|---|
| `<start>` | Entry point; defines trigger/filters | All types |
| `<decisions>` | If/else branching based on conditions | All types |
| `<assignments>` | Set or change variable values | All types |
| `<recordLookups>` | SOQL query — get one or many records | All types |
| `<recordUpdates>` | Update existing records | All types |
| `<recordCreates>` | Insert new records | All types |
| `<recordDeletes>` | Delete records | All types |
| `<screens>` | Display UI to users; collect input | Screen Flow only |
| `<schedules>` | Define run frequency/time | Scheduled only |
| `<variables>` | Store data; define inputs/outputs | All types |
| `<subflows>` | Invoke another flow as a child | All types |
| `<actionCalls>` | Call Apex actions, Send Email, Post to Chatter | All types |

---

## Run Timing Reference (Record-Triggered Flows)

| Timing | When It Runs | Can Update | Cannot Do |
|---|---|---|---|
| **Before Save** | Before record is written to DB | Same record fields via `$Record` | DML on other objects |
| **After Save** | After record is committed | Other objects via DML elements | Edit `$Record` fields |

**Rule of thumb:** Use Before Save for same-record field updates (faster, no governor limit impact). Use After Save for everything else.

---

## Flow Type Decision Guide

```
Need a user interface?
  └─ YES → Screen Flow
  └─ NO  → What triggers it?
              ├─ Record saved/deleted → Record-Triggered Flow
              ├─ A date/time schedule → Scheduled-Triggered Flow
              ├─ Called from Apex or another Flow → Autolaunched Flow
              └─ Platform Event published → Platform Event-Triggered Flow
```

---

## Best Practices Checklist
- [ ] **Before Save for same-record updates** — avoids an extra DML statement and governor limit usage
- [ ] **After Save for cross-object updates** — needed when updating related records (e.g., Candidate when Offer changes)
- [ ] **Activate in Setup** — deployment sets status to `Inactive`; must manually activate
- [ ] **One active flow per object per trigger event** — combine logic into one flow to avoid order-of-execution issues
- [ ] **Fault paths on every DML element** — `<faultConnector>` prevents silent failures; log or display a meaningful error
- [ ] **Avoid DML/SOQL inside loops** — use collection variables and bulk DML elements outside the loop
- [ ] **Use `$Record` not a record lookup** — in Before Save flows, `$Record` references the triggering record; a lookup is redundant and wastes a SOQL query
- [ ] **Entry conditions to limit scope** — use `<filters>` so the flow only runs on relevant records, not every save
- [ ] **API version 66.0** — matches the project's `sfdx-project.json`
- [ ] **Descriptive element labels** — name elements like "Get Related Candidate" not "Record Lookup 1"
- [ ] **Test in sandbox first** — always validate logic before deploying to production
- [ ] **Check flow run history** — Setup → Flows → Paused and Failed Flow Interviews for debugging
