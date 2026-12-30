/**
 * Outcome returned by CallWrapUpService.saveAndSync so the LWC can show
 * whether VoiceCall fields changed and whether the linked Case was synced.
 */
public class WrapUpSaveResult {
    @AuraEnabled public Boolean voiceCallUpdated;
    @AuraEnabled public Boolean caseSynced;

    public WrapUpSaveResult(Boolean voiceCallUpdated, Boolean caseSynced) {
        this.voiceCallUpdated = voiceCallUpdated;
        this.caseSynced = caseSynced;
    }
}
