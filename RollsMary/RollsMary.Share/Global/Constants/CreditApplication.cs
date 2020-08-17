using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public class CreditApplication {
        public enum CREDIT_APP_TEMP_MAIN_TYPE {
            NEW,
            INCREASE,
            REDUCE,
            EXTEND
        }

        public readonly static List<CREDIT_APP_TEMP_MAIN_TYPE> VALID_APPLIED_AMT_SKIP_LIST = new List<CREDIT_APP_TEMP_MAIN_TYPE>() {
            CREDIT_APP_TEMP_MAIN_TYPE.EXTEND
        };

        public readonly static List<CREDIT_APP_TEMP_MAIN_TYPE> VALID_CREDIT_EXPIRY_DATE_SKIP_LIST = new List<CREDIT_APP_TEMP_MAIN_TYPE>() {
            CREDIT_APP_TEMP_MAIN_TYPE.INCREASE,
            CREDIT_APP_TEMP_MAIN_TYPE.REDUCE
        };

        public readonly static List<CreditApplicationStatus> VALID_STATUS_LIST = new List<CreditApplicationStatus>() {
            CreditApplicationStatus.REVIEWING, CreditApplicationStatus.PENDING, CreditApplicationStatus.APPROVED, CreditApplicationStatus.REJECTED, CreditApplicationStatus.CANCELLED, CreditApplicationStatus.CAGECOMPLETE, CreditApplicationStatus.CAGECANCEL
        };
    }
}
