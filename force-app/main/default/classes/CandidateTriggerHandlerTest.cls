@isTest
private class CandidateTriggerHandlerTest {

    private static Integer seq = 0;

    private static Candidate__c buildCandidate(String name, Decimal experience, String source, String status) {
        seq++;
        Candidate__c c = new Candidate__c(
            Name          = name,
            Email__c      = 'cand' + seq + '@test.example.com',
            Phone__c      = '(555) 100-' + String.valueOf(seq).leftPad(4, '0'),
            Experience__c = experience,
            Source__c     = source
        );
        if (status != null) c.Status__c = status;
        return c;
    }

    // ── Experience tier tests (insert) ──────────────────────────────────────

    @isTest
    static void testInsert_NullExp_NullSource() {
        Candidate__c c = buildCandidate('Null Both', null, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(0, c.Candidate_Score__c, 'Score should be 0 when both Experience and Source are null');
        System.assertEquals('New', c.Status__c, 'Status should be New for score 0');
    }

    @isTest
    static void testInsert_Exp0() {
        Candidate__c c = buildCandidate('Exp Zero', 0.0, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(10, c.Candidate_Score__c, 'Score should be 10 for 0 years experience');
        System.assertEquals('New', c.Status__c);
    }

    @isTest
    static void testInsert_Exp2() {
        Candidate__c c = buildCandidate('Exp Two', 2.0, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(25, c.Candidate_Score__c, 'Score should be 25 for 2 years experience');
        System.assertEquals('New', c.Status__c);
    }

    @isTest
    static void testInsert_Exp4() {
        Candidate__c c = buildCandidate('Exp Four', 4.0, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(40, c.Candidate_Score__c, 'Score should be 40 for 4 years experience');
        System.assertEquals('New', c.Status__c);
    }

    @isTest
    static void testInsert_Exp6() {
        Candidate__c c = buildCandidate('Exp Six', 6.0, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(52, c.Candidate_Score__c, 'Score should be 52 for 6 years experience');
        System.assertEquals('New', c.Status__c);
    }

    @isTest
    static void testInsert_Exp9() {
        Candidate__c c = buildCandidate('Exp Nine', 9.0, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(57, c.Candidate_Score__c, 'Score should be 57 for 9 years experience');
        System.assertEquals('New', c.Status__c);
    }

    @isTest
    static void testInsert_Exp12() {
        Candidate__c c = buildCandidate('Exp Twelve', 12.0, null, null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(60, c.Candidate_Score__c, 'Score should be 60 for 10+ years experience');
        System.assertEquals('New', c.Status__c);
    }

    // ── Source value tests ───────────────────────────────────────────────────

    @isTest
    static void testInsert_AllSixSources() {
        Map<String, Decimal> expectedScores = new Map<String, Decimal>{
            'Referral'        => 40,
            'LinkedIn'        => 32,
            'Company Website' => 28,
            'Job Portal'      => 24,
            'Campus Drive'    => 20,
            'Walk-In'         => 16
        };
        List<Candidate__c> candidates = new List<Candidate__c>();
        Integer i = 1;
        for (String src : expectedScores.keySet()) {
            candidates.add(buildCandidate('SrcTest ' + i++, null, src, null));
        }
        Test.startTest();
        insert candidates;
        Test.stopTest();
        List<Candidate__c> results = [SELECT Source__c, Candidate_Score__c FROM Candidate__c WHERE Name LIKE 'SrcTest %'];
        System.assertEquals(6, results.size(), '6 source-test records should be present');
        for (Candidate__c result : results) {
            Decimal expected = expectedScores.get(result.Source__c);
            System.assertEquals(expected, result.Candidate_Score__c, 'Incorrect score for source: ' + result.Source__c);
        }
    }

    @isTest
    static void testInsert_HighScore_StatusInReview() {
        // Exp=12 (60 pts) + Referral (40 pts) = 100 → In Review
        Candidate__c c = buildCandidate('High Scorer', 12.0, 'Referral', null);
        Test.startTest();
        insert c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(100, c.Candidate_Score__c, 'Max score should be 100');
        System.assertEquals('In Review', c.Status__c, 'Score 100 should set Status to In Review');
    }

    @isTest
    static void testInsert_BoundaryScore() {
        // Score 72 (above boundary): Exp=6 (52) + Campus Drive (20) = 72 → In Review
        Candidate__c above = buildCandidate('Above Boundary', 6.0, 'Campus Drive', null);
        // Score 65 (below boundary): Exp=1 (25) + Referral (40) = 65 → New
        Candidate__c below = buildCandidate('Below Boundary', 1.0, 'Referral', null);
        Test.startTest();
        insert new List<Candidate__c>{ above, below };
        Test.stopTest();
        above = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :above.Id];
        below = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :below.Id];
        System.assertEquals(72, above.Candidate_Score__c, 'Score should be 72');
        System.assertEquals('In Review', above.Status__c, 'Score 72 (>= 70) should set In Review');
        System.assertEquals(65, below.Candidate_Score__c, 'Score should be 65');
        System.assertEquals('New', below.Status__c, 'Score 65 (< 70) should remain New');
    }

    // ── Status guard tests ───────────────────────────────────────────────────

    @isTest
    static void testUpdate_StatusRejected_NotOverwritten() {
        Candidate__c c = buildCandidate('Rejected Cand', 12.0, 'Referral', null);
        insert c;
        // Set to Rejected — trigger fires but Experience/Source unchanged, no recalc
        c.Status__c = 'Rejected';
        update c;
        // Now change Experience to force recalculation
        c = [SELECT Id, Experience__c, Source__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        c.Experience__c = 1.0;
        Test.startTest();
        update c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals('Rejected', c.Status__c, 'Trigger must not overwrite Status when Rejected');
        System.assertEquals(65, c.Candidate_Score__c, 'Score should recalculate to 65 (25 + 40)');
    }

    @isTest
    static void testUpdate_StatusOffered_NotOverwritten() {
        Candidate__c c = buildCandidate('Offered Cand', 12.0, 'Referral', null);
        insert c;
        c.Status__c = 'Offered';
        update c;
        c = [SELECT Id, Experience__c, Source__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        c.Experience__c = 0.0;
        Test.startTest();
        update c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals('Offered', c.Status__c, 'Trigger must not overwrite Status when Offered');
        System.assertEquals(50, c.Candidate_Score__c, 'Score should recalculate to 50 (10 + 40)');
    }

    @isTest
    static void testUpdate_StatusInterviewScheduled_NotOverwritten() {
        Candidate__c c = buildCandidate('Interview Cand', 12.0, 'Referral', null);
        insert c;
        c.Status__c = 'Interview Scheduled';
        update c;
        c = [SELECT Id, Experience__c, Source__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        c.Experience__c = 0.0;
        Test.startTest();
        update c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals('Interview Scheduled', c.Status__c, 'Trigger must not overwrite Status when Interview Scheduled');
    }

    // ── Change detection tests ───────────────────────────────────────────────

    @isTest
    static void testUpdate_ExperienceChanges_ScoreRecalculated() {
        // Start: Exp=0 (10 pts) + Walk-In (16 pts) = 26
        Candidate__c c = buildCandidate('Exp Change', 0.0, 'Walk-In', null);
        insert c;
        c = [SELECT Id, Experience__c, Source__c FROM Candidate__c WHERE Id = :c.Id];
        // Change Exp to 12 → 60 + 16 = 76 → In Review
        c.Experience__c = 12.0;
        Test.startTest();
        update c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(76, c.Candidate_Score__c, 'Score should recalculate to 76 after experience change');
        System.assertEquals('In Review', c.Status__c, '76 >= 70 should set In Review');
    }

    @isTest
    static void testUpdate_SourceChanges_ScoreRecalculated() {
        // Start: Exp=12 (60 pts) + Walk-In (16 pts) = 76
        Candidate__c c = buildCandidate('Source Change', 12.0, 'Walk-In', null);
        insert c;
        c = [SELECT Id, Experience__c, Source__c FROM Candidate__c WHERE Id = :c.Id];
        // Change Source to Referral → 60 + 40 = 100
        c.Source__c = 'Referral';
        Test.startTest();
        update c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c, Status__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(100, c.Candidate_Score__c, 'Score should recalculate to 100 after source change');
        System.assertEquals('In Review', c.Status__c);
    }

    @isTest
    static void testUpdate_NoRelevantFieldChange_ScoreUnchanged() {
        // Exp=6 (52 pts) + LinkedIn (32 pts) = 84
        Candidate__c c = buildCandidate('No Change', 6.0, 'LinkedIn', null);
        insert c;
        Decimal originalScore = [SELECT Candidate_Score__c FROM Candidate__c WHERE Id = :c.Id].Candidate_Score__c;
        // Update a non-scoring field only
        c.LinkedIn_URL__c = 'https://linkedin.com/in/nochange';
        Test.startTest();
        update c;
        Test.stopTest();
        c = [SELECT Candidate_Score__c FROM Candidate__c WHERE Id = :c.Id];
        System.assertEquals(originalScore, c.Candidate_Score__c, 'Score must not change when non-scoring fields are updated');
    }

    // ── Bulk test ────────────────────────────────────────────────────────────

    @isTest
    static void testBulkInsert_200Records() {
        String[] sources = new String[]{
            'Referral', 'LinkedIn', 'Company Website', 'Job Portal', 'Campus Drive', 'Walk-In'
        };
        List<Candidate__c> candidates = new List<Candidate__c>();
        for (Integer i = 0; i < 200; i++) {
            candidates.add(buildCandidate(
                'Bulk ' + i,
                Decimal.valueOf(Math.mod(i, 11)),
                sources[Math.mod(i, 6)],
                null
            ));
        }
        Test.startTest();
        insert candidates;
        Test.stopTest();
        List<Candidate__c> results = [SELECT Candidate_Score__c FROM Candidate__c WHERE Name LIKE 'Bulk %'];
        System.assertEquals(200, results.size(), '200 records should be inserted');
        for (Candidate__c result : results) {
            System.assertNotEquals(null, result.Candidate_Score__c, 'Score must not be null after bulk insert');
        }
    }
}
