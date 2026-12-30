/**
 * Asynchronous post-call Queueable runner so QA scoring never blocks
 * the live Service Console call screen.
 */
public with sharing class CallQaQueueable implements Queueable, Database.AllowsCallouts {
    private final Id voiceCallId;
    private final CallQaScoringService.HandlerType handler;
    private final String transcript;

    public CallQaQueueable(
        Id voiceCallId,
        CallQaScoringService.HandlerType handler,
        String transcript
    ) {
        this.voiceCallId = voiceCallId;
        this.handler = handler;
        this.transcript = transcript;
    }

    public void execute(QueueableContext context) {
        CallQaScoringService.scoreCall(voiceCallId, handler, transcript);
    }
}
