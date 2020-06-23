using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public class AgentApplication {

        public enum RecType {
            ACCOUNT_APP,
            CREDIT_APP,
            PENALTY_APP,
            SHARE_APP,
            POINT_APP,
            SPECIFICCOMM_APP,
            RETURNCOMM_APP
        }

        public enum SubRecType {
            ACCOUNT_APP,
            CREDIT_LONG_APP,
            CREDIT_TEMP_APP,
            PENALTY_APP,
            SHARE_APP,
            POINT_APP,
            SPECIFICCOMM_APP,
            RETURNCOMM_APP
        }

        public class CreditSubRecType {
            public const string CREDIT_LONG_APP = "CREDIT_LONG_APP";
            public const string CREDIT_TEMP_APP = "CREDIT_TEMP_APP";
        }

        public readonly static List<AgentApplicationStatus> VALID_STATUS_LIST = new List<AgentApplicationStatus>() {
            AgentApplicationStatus.REVIEWING, AgentApplicationStatus.PENDING, AgentApplicationStatus.APPROVED, AgentApplicationStatus.REJECTED, AgentApplicationStatus.CANCELLED, AgentApplicationStatus.DEPTCOMPLETE, AgentApplicationStatus.DEPTCANCEL
        };

        public readonly static List<SubRecType> VALID_SUB_REC_TYPE_LIST = new List<SubRecType>() {
            SubRecType.ACCOUNT_APP, SubRecType.CREDIT_LONG_APP, SubRecType.CREDIT_TEMP_APP, SubRecType.PENALTY_APP, SubRecType.SHARE_APP, SubRecType.POINT_APP
        };
    }
}
