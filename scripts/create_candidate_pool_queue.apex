// Create the Candidate Pool Queue
Group q = new Group(
    Name = 'Candidate Pool Queue',
    DeveloperName = 'Candidate_Pool_Queue',
    Type = 'Queue',
    DoesIncludeBosses = false,
    DoesNotifyMembers = false
);
insert q;

// Associate Candidate__c as a supported object for this queue
QueueSobject qs = new QueueSobject(
    QueueId = q.Id,
    SobjectType = 'Candidate__c'
);
insert qs;

System.debug('Queue created: ' + q.Id + ' — ' + q.Name);
System.debug('QueueSobject created: ' + qs.Id);
