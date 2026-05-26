# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a **Salesforce DX (SFDX) project** — an Enterprise HR Suite for talent acquisition and employee lifecycle management, built on Salesforce API version 66.0.



## Commands

### Linting and Formatting
```bash
npm run lint                  # ESLint on Aura/LWC JavaScript
npm run prettier              # Format code with Prettier
npm run prettier:verify       # Verify formatting without changes
```

### Testing
```bash
npm test                      # Run all unit tests (sfdx-lwc-jest)
npm run test:unit             # Same as above
npm run test:unit:watch       # Watch mode
npm run test:unit:debug       # Debug mode
npm run test:unit:coverage    # Generate coverage report
```

### Salesforce Deployment

> **Preferred:** Use the Salesforce MCP tools (`mcp__Salesforce__deploy_metadata`, `mcp__Salesforce__retrieve_metadata`) for all deployments. Fall back to the CLI commands below only if MCP is unavailable.

```bash
sf org login web --set-default --alias <alias>          # Authenticate to org
sf project deploy start --target-org <alias>            # Deploy metadata
sf org assign permset --name HR_Admin --target-org <alias>      # Assign permission sets
sf data import tree --files data/<Object__c>.csv --target-org <alias>  # Import sample data
```

### Scratch Org Development
```bash
sf org create scratch --set-default --alias <alias> --definition-file config/project-scratch-def.json
sf project deploy start --target-org <alias>
```

## Architecture

### Data Model

Six custom objects form a recruitment-to-employee pipeline:

| Object | Role | Key Relationships |
|---|---|---|
| `Candidate__c` | Applicant profiles | Parent of Application__c (Master-Detail) |
| `Job_Position__c` | Open requisitions | Parent of Application__c (Master-Detail); has 4 roll-up summary fields |
| `Application__c` | Junction between Candidate and Position | AutoNumber: `APP-{0000}`; sharing = ControlledByParent |
| `Interview__c` | Interview scheduling/feedback | Lookup to Candidate__c and Job_Position__c |
| `Offer__c` | Job offer tracking | Lookup to Candidate__c and Job_Position__c |
| `Employee__c` | Hired employee records | Self-lookup (Manager__c) for org hierarchy; Lookup to Candidate__c |

**Pipeline flow:**
```
Candidate__c → Application__c ← Job_Position__c
                    ↓
             Interview__c → Offer__c → Employee__c
```

`Job_Position__c` aggregates child data via roll-up summaries: `Total_Applications`, `Selected_Candidates`, `Rejected_Applications`, `Offers_Extended`.

### Permission Model

Three permission sets control access:
- **HR_Admin** — Full CRUD + Modify/View All on all objects
- **Recruiter** — Create/Edit/Read + View All on recruitment objects
- **Hiring_Manager** — Read-only with selective edit

### Metadata Layout

All Salesforce metadata lives under `force-app/main/default/`. The LWC (`lwc/`), Aura (`aura/`), Apex classes (`classes/`), and triggers (`triggers/`) directories exist but are currently empty — this is a declarative-only build.

### Sample Data

`data/` contains CSV files (10 records each) for all six objects and a `DATA_IMPORT_PLAN.md` with import order and dependency instructions. Import order matters due to master-detail relationships: Candidate__c and Job_Position__c before Application__c.

## Key Files

- `sfdx-project.json` — SFDX project config (API version 66.0, namespace empty, default path `force-app`)
- `config/project-scratch-def.json` — Scratch org definition
- `eslint.config.js` — ESLint rules for Aura, LWC, and Jest environments
- `jest.config.js` — Jest config via `@salesforce/sfdx-lwc-jest`
- `.prettierrc` — Prettier config covering Apex, XML, JS, HTML
- `DEPLOYMENT_GUIDE.md` — Full step-by-step deployment and post-setup instructions
- `BUILD_SUMMARY.md` — Completion status (44/44 MVP fields, 6/6 objects)

## Custom Commands

Project-specific skills live in `.claude/commands/`. Claude invokes them automatically when the task matches, or they can be triggered explicitly as `/command-name` slash commands. Each command asks for inputs, generates the correct metadata XML, and provides `sf` CLI deploy steps.

### When to Use Each Command

| Command | Use When... |
|---|---|
| `sf-create-object` | Creating a new custom object or business entity |
| `sf-create-fields` | Adding one or more fields to an existing object |
| `sf-create-relationship` | Linking two objects via Lookup, Master-Detail, Many-to-Many, or Hierarchical relationship |
| `create-recordtype` | Creating a record type on an object to support different business processes |
| `create-pagelayout` | Creating a page layout for a record type (always run after `create-recordtype`) |
| `sf-create-apex-class` | Writing an Apex class, trigger handler, controller, or batch job |
| `sf-create-permission-set` | Creating a permission set or granting access to specific users/roles beyond their profile |
| `sf-create-validation-rule` | Enforcing data quality — required fields, date logic, format checks, or range constraints |
| `sf-create-duplicate-rule` | Detecting or blocking duplicate records on an object |
| `sf-create-sharing-rule` | Sharing records with a role or group based on field criteria or record ownership |
| `sf-create-app` | Creating a new Lightning app or custom navigation experience |
| `sf-create-flow` | Creating any type of Lightning Flow (Screen, Record-Triggered, Scheduled, Autolaunched, Platform Event) |

### Command Dependencies

Run commands in this order when building from scratch:

```
sf-create-object          → sf-create-fields → sf-create-relationship
create-recordtype         → create-pagelayout
sf-create-permission-set  → (assign via sf org assign permset)
sf-create-sharing-rule    → (requires OWD to be Private or Public Read Only)
sf-create-duplicate-rule  → (matching rule deployed before duplicate rule)
```

> `Application__c` uses `ControlledByParent` sharing — skip `sf-create-sharing-rule` for it.
