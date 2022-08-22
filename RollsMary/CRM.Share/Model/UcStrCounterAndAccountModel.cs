using System;

namespace CRM.Share.Model {

    public class UcStrCounterAndAccountModel {
        public long pDebitCounterRid { get; set; }

        public long pReqCounterRid { get; set; }

        public string pReqAgentCodeIn { get; set; }

        public string pDebitAgentCodeIn { get; set; }

        public string pAsstBooker { get; set; }

        public string pAssBookerTel { get; set; }

        public long pReqCustomerRid { get; set; }

        public string pReqDepartment { get; set; }

        public long pReqUserRid { get; set; }

        public long pDebitCustomerRid { get; set; }

        public string pApprovalAgentCodeIn { get; set; }

        public string ComboText { get; set; }

        public long pEventCodeRid { get; set; }

        public string pDeptFollwedCd { get; set; }

        public string pOwnerAuthTelephone { get; set; }

        public string pAsstBookerEmail { get; set; }

        public string pStaffTelephone { get; set; }

        public long pStaffFollwedRid { get; set; }

        public decimal pDepositAmt { get; set; }

        public DateTime? pDepositDebitDate { get; set; }

        public string pCoordinator { get; set; }

        public string pUser { get; set; }

        public char pIsUser { get; set; }

    }
}