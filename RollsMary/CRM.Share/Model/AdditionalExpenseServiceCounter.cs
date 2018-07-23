using System;

namespace CRM.Share.Model {

    public class AdditionalExpenseServiceCounter {
        public string wRefNo { get; set; }

        public string wAgentCode1 { get; set; }

        public string wAgentCode2 { get; set; }

        public string wAgentCName1 { get; set; }

        public string wAgentCName2 { get; set; }

        public string wOwnerCode { get; set; }

        public string wDebitStrCounter { get; set; }

        public string wReqStrCounter { get; set; }

        public string wAccountRequested { get; set; }

        public string wDebitAccount { get; set; }

        public string wDebitAccountName { get; set; }

        public string wAssistantBooker { get; set; }

        public string wAssistantBookerId { get; set; }

        public string wAssistantBookerPhn { get; set; }

        public string wClientRequested { get; set; }

        public string wClientRequestedName { get; set; }

        public string wDebitClientAccount { get; set; }

        public string wDebitClientAccountName { get; set; }

        public string wStaffRequested { get; set; }

        public string wStaffRequestedName { get; set; }

        public string wDepartmentRequested { get; set; }

        public DateTime? wDebitDate { get; set; }

        public DateTime? wExpDt { get; set; }

        public long wEventCodeRid { get; set; }

        public string wAsstBookerEmail { get; set; }
        public string wDeptFollwedCd { get; set; }
        public long wStaffFollwedRid { get; set; }
        public string wStaffTelephone { get; set; }
        public string wOwnerAuthTelephone { get; set; }

        public long wTravePkgRid { get; set; }

        public decimal wDepositAmt { get; set; }

        public string wCoordinator { get; set; }
        public char wIsUser { get; set; }
        public string wUser { get; set; }
    }
}