using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public class AgentApplication {
        public const string CAGE_COMP_NO_SYS_ITEM_CODE = "CA_APPROVAL_COMP";
        public enum RecType {
            ACCOUNT_APP,
            CREDIT_APP,
            PENALTY_APP,
            SHARE_APP,
            POINT_APP,
            SPECIFICCOMM_APP,
            RETURNCOMM_APP,
            CREDITCONTROL_APP,
            INSREBATE_APP
        }

        public enum SubRecType {
            ACCOUNT_APP,
            CREDIT_LONG_APP,
            CREDIT_TEMP_APP,
            PENALTY_APP,
            SHARE_APP,
            POINT_APP,
            SPECIFICCOMM_APP,
            RETURNCOMM_APP,
            CREDITCONTROL_APP,
            INSREBATE_APP
        }

        public readonly static List<AgentApplicationStatus> VALID_STATUS_LIST = new List<AgentApplicationStatus>() {
            AgentApplicationStatus.REVIEWING, AgentApplicationStatus.PENDING, AgentApplicationStatus.APPROVED, AgentApplicationStatus.REJECTED, AgentApplicationStatus.CANCELLED, AgentApplicationStatus.DEPTFELLOW, AgentApplicationStatus.DEPTCOMPLETE, AgentApplicationStatus.DEPTCANCEL
        };

        public readonly static List<SubRecType> VALID_SUB_REC_TYPE_LIST = new List<SubRecType>() {
            SubRecType.ACCOUNT_APP, SubRecType.CREDIT_LONG_APP, SubRecType.CREDIT_TEMP_APP, SubRecType.PENALTY_APP, SubRecType.SHARE_APP, SubRecType.POINT_APP, SubRecType.SPECIFICCOMM_APP, SubRecType.RETURNCOMM_APP, SubRecType.INSREBATE_APP
        };

        public readonly static List<SubRecType> VALID_CAGE_SUB_REC_TYPE_LIST = new List<SubRecType>() {
            SubRecType.ACCOUNT_APP, SubRecType.CREDIT_LONG_APP, SubRecType.CREDIT_TEMP_APP, SubRecType.SHARE_APP,SubRecType.CREDITCONTROL_APP, SubRecType.INSREBATE_APP
        };

        public readonly static List<SubRecType> VALID_MEMBER_SUB_REC_TYPE_LIST = new List<SubRecType>() {
            SubRecType.POINT_APP
        };

        public readonly static List<SubRecType> VALID_CENTRALCREDIT_SUB_REC_TYPE_LIST = new List<SubRecType>() {
            SubRecType.PENALTY_APP, SubRecType.RETURNCOMM_APP
        };

        public readonly static List<SubRecType> VALID_ACCOUNT_SUB_REC_TYPE_LIST = new List<SubRecType>() {
            SubRecType.SPECIFICCOMM_APP
        };
    }
}
