# Data Import Plan for Employee Onboarding Management

## Overview
This document provides instructions for importing 10 sample records into each of the 6 custom objects in the Employee Onboarding Management system.

## Import Order (Critical!)
Due to object relationships, data must be imported in the following order:

1. **Candidate__c** (Independent object)
2. **Job_Position__c** (Independent object)
3. **Application__c** (Depends on Candidate__c and Job_Position__c)
4. **Interview__c** (Depends on Candidate__c and Job_Position__c)
5. **Offer__c** (Depends on Candidate__c and Job_Position__c)
6. **Employee__c** (Depends on Candidate__c and self-lookup for Manager__c)

## Data Files Created

### 1. Candidate__c.csv
- **Records**: 10 candidates with diverse backgrounds
- **Fields**: Name, Email, Phone, Experience, Status, Source, Sub_Source, Candidate_Score, LinkedIn_URL, Expected_CTC
- **Key Data**: Mix of active/inactive candidates from various sources (Job Portal, Referral, Recruiter, Career Fair, Direct Application)

### 2. Job_Position__c.csv
- **Records**: 10 job positions across different departments
- **Fields**: Name (Position Title), Department, Number_of_Openings, Status, Hiring_Manager, Job_Description, Budget, Min_Experience
- **Key Data**: Open, Closed, and On Hold positions in Engineering, Marketing, Analytics, HR, Product, Sales, Finance, Design, and Customer Success

### 3. Application__c.csv
- **Records**: 10 applications linking candidates to job positions
- **Fields**: Candidate__c (lookup), Job_Position__c (lookup), Application_Stage, Applied_Date, Rejection_Reason, Recruiter_Notes
- **Key Data**: Applications in various stages (Screening, Interview, Offer, Hired, Rejected, On Hold)

### 4. Interview__c.csv
- **Records**: 10 interview records
- **Fields**: Candidate__c (lookup), Job_Position__c (lookup), Status
- **Key Data**: Mix of Scheduled, Completed, and Cancelled interviews

### 5. Offer__c.csv
- **Records**: 10 offer records
- **Fields**: Candidate__c (lookup), Job_Position__c (lookup), Salary, Status
- **Key Data**: Offers in various states (Pending, Accepted, Rejected, Withdrawn, Draft)

### 6. Employee__c.csv
- **Records**: 10 employee records
- **Fields**: Name, Employee_ID, Manager__c (lookup), Candidate__c (lookup), Status, Department, Joining_Date
- **Key Data**: Active, Onboarding, and Inactive employees with hierarchical manager relationships

## Import Methods

### Option 1: Using Salesforce Data Import Wizard (Recommended for Beginners)
1. Log in to your Salesforce org
2. Navigate to Setup → Data → Data Import Wizard
3. Choose the object to import
4. Upload the corresponding CSV file
5. Map the fields (ensure lookup fields are mapped correctly)
6. Start the import
7. Repeat for each object in the order specified above

### Option 2: Using Salesforce CLI and Data Loader
```bash
# Navigate to the data directory
cd data

# Import Candidates
sf data import tree --plan candidate-plan.json --target-org <your-org-alias>

# Or use individual imports
sf data import bulk --sobject Candidate__c --file Candidate__c.csv --target-org <your-org-alias>
sf data import bulk --sobject Job_Position__c --file Job_Position__c.csv --target-org <your-org-alias>
sf data import bulk --sobject Application__c --file Application__c.csv --target-org <your-org-alias>
sf data import bulk --sobject Interview__c --file Interview__c.csv --target-org <your-org-alias>
sf data import bulk --sobject Offer__c --file Offer__c.csv --target-org <your-org-alias>
sf data import bulk --sobject Employee__c --file Employee__c.csv --target-org <your-org-alias>
```

### Option 3: Using Dataloader.io or Third-Party Tools
1. Connect to your Salesforce org
2. Select the object
3. Upload the CSV file
4. Map fields appropriately
5. Execute the import
6. Follow the import order specified above

## Important Notes

### Lookup Field Mapping
- **Application__c**: The CSV contains names for Candidate__c and Job_Position__c lookups. During import, you'll need to match these to existing record IDs or use External IDs.
- **Interview__c**: Same lookup mapping required for Candidate__c and Job_Position__c
- **Offer__c**: Same lookup mapping required for Candidate__c and Job_Position__c
- **Employee__c**: 
  - Candidate__c lookup needs mapping
  - Manager__c is a hierarchical lookup - Emily Davis (EMP-001) has no manager and serves as manager for others

### Data Validation
After import, verify:
1. All 10 records imported successfully for each object
2. Lookup relationships are correctly established
3. Roll-up summary fields on Job_Position__c are calculating correctly:
   - Total_Applications__c
   - Selected_Candidates__c
   - Rejected_Applications__c
   - Offers_Extended__c

### Troubleshooting
- **Lookup Resolution Errors**: Ensure parent records (Candidates and Job Positions) are imported before child records
- **Field Mapping Issues**: Check that field API names match exactly
- **Data Format Errors**: Verify date formats (YYYY-MM-DD) and number formats
- **Validation Rule Errors**: Temporarily deactivate validation rules if necessary during initial data load

## Data Characteristics

### Realistic Data Scenarios
1. **Complete Hiring Journey**: Emily Davis - Applied → Interviewed → Offered → Accepted → Hired → Active Employee
2. **Pending Applications**: John Smith, Sarah Johnson - In various interview stages
3. **Rejected Candidate**: David Anderson - Application rejected due to skill gap
4. **On Hold Position**: Lisa Thompson - UX Designer position currently on hold
5. **Hierarchical Structure**: Employees with manager relationships (Emily Davis as top-level manager)

### Sample Queries to Validate Data
```sql
-- Count records per object
SELECT COUNT() FROM Candidate__c
SELECT COUNT() FROM Job_Position__c
SELECT COUNT() FROM Application__c
SELECT COUNT() FROM Interview__c
SELECT COUNT() FROM Offer__c
SELECT COUNT() FROM Employee__c

-- Verify relationships
SELECT Name, (SELECT Name FROM Applications__r) FROM Candidate__c
SELECT Name, (SELECT Name FROM Applications__r) FROM Job_Position__c
SELECT Name, Candidate__r.Name, Job_Position__r.Name FROM Application__c
SELECT Name, Candidate__r.Name, Job_Position__r.Name FROM Interview__c
SELECT Candidate__r.Name, Job_Position__r.Name, Salary__c FROM Offer__c
SELECT Name, Manager__r.Name, Candidate__r.Name, Department__c FROM Employee__c
```

## Next Steps After Import

1. **Verify Data**: Log into your org and navigate to each object tab
2. **Check Relationships**: Ensure lookups are properly linked
3. **Review Reports**: Create reports to analyze the imported data
4. **Test Functionality**: Test any automation, validation rules, or flows
5. **Update Security**: Assign appropriate permission sets (HR_Admin, Recruiter, Hiring_Manager)

## Contact Information
For questions about this import or additional data needs, consult the project documentation or deployment guide.
