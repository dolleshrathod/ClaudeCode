public with sharing class CandidateTriggerHandler {

    private static final Set<String> PROTECTED_STATUSES = new Set<String>{
        'Interview Scheduled', 'Offered', 'Hired', 'Rejected'
    };

    public void beforeInsert(List<Candidate__c> newList) {
        for (Candidate__c rec : newList) {
            calculateAndApply(rec);
        }
    }

    public void beforeUpdate(List<Candidate__c> newList, Map<Id, Candidate__c> oldMap) {
        for (Candidate__c rec : newList) {
            Candidate__c old = oldMap.get(rec.Id);
            if (rec.Experience__c != old.Experience__c || rec.Source__c != old.Source__c) {
                calculateAndApply(rec);
            }
        }
    }

    private void calculateAndApply(Candidate__c rec) {
        Decimal score = getExperienceScore(rec.Experience__c) + getSourceScore(rec.Source__c);
        rec.Candidate_Score__c = score;
        rec.Status__c = resolveStatus(rec.Status__c, score);
    }

    private Decimal getExperienceScore(Decimal experience) {
        if (experience == null) return 0;
        if (experience < 1)  return 10;
        if (experience < 3)  return 25;
        if (experience < 5)  return 40;
        if (experience < 8)  return 52;
        if (experience < 10) return 57;
        return 60;
    }

    private Decimal getSourceScore(String source) {
        if (String.isBlank(source))      return 0;
        if (source == 'Referral')        return 40;
        if (source == 'LinkedIn')        return 32;
        if (source == 'Company Website') return 28;
        if (source == 'Job Portal')      return 24;
        if (source == 'Campus Drive')    return 20;
        if (source == 'Walk-In')         return 16;
        return 0;
    }

    private String resolveStatus(String currentStatus, Decimal score) {
        if (PROTECTED_STATUSES.contains(currentStatus)) {
            return currentStatus;
        }
        return score >= 70 ? 'In Review' : 'New';
    }
}
