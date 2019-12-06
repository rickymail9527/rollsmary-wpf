namespace RollsMary.Share.Global.Constants {

    public class CRM_Schedule_RecStatus {
        public const char PENDING = 'P';
        public const char IN_PROGRESS = 'A';
        public const char COMPLETED = 'T';

        public readonly static char[] IN_PROGRESS_REC_STATUS_LIST = new char[] { PENDING, IN_PROGRESS };
    }
}
