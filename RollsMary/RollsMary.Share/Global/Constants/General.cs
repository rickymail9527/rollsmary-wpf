using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public static class General {
        public readonly static List<RecordStatus> VALID_RECORD_STATUS_LIST = new List<RecordStatus>() {
            RecordStatus.INSERT, RecordStatus.UPDATE, RecordStatus.DELETE
        };
        public enum CommonBasicStatus {
            ACTIVE = 'A',
            TERMINATED = 'T'
        }
    }
}
