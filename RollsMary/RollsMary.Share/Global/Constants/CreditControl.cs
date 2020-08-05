using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public static class CreditControl {
        public readonly static List<CreditControlStatus> VALID_STATUS_LIST = new List<CreditControlStatus>() {
            CreditControlStatus.ACTIVE, CreditControlStatus.TERMINATED
        };
    }
}
