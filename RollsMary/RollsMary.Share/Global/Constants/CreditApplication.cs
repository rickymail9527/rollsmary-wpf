using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public static class CreditApplication {
        public readonly static List<CreditApplicationStatus> VALID_STATUS_LIST = new List<CreditApplicationStatus>() {
            CreditApplicationStatus.REVIEWING, CreditApplicationStatus.PENDING, CreditApplicationStatus.APPROVED, CreditApplicationStatus.REJECTED, CreditApplicationStatus.CANCELLED, CreditApplicationStatus.CAGECOMPLETE, CreditApplicationStatus.CAGECANCEL
        };
    }
}
