using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public static class NonStandardLossNotice {
        public const char PENDING = 'P',
                          SUBMITTED = 'A',
                          DELETED = 'T';
        public readonly static List<char> VALID_STATUS_LIST = new List<char>() {
            PENDING, SUBMITTED, DELETED
        };
    }
}
