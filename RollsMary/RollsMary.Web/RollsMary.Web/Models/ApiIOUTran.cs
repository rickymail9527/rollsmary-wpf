using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class - 2.	IOUTran
    /// </summary>
    public class ApiIOUTran : ApiBaseAgent {
        public DateTime wDate { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wShift { get; set; }
        public string wCounter { get; set; }
        public string wTranType { get; set; }
        public string wIOUType { get; set; }
        public string wAgentCodeInRoll { get; set; }
        public string wAgentStaff { get; set; }
        public string wBorrower { get; set; }
        public DateTime? wOrgDate { get; set; }
        public string wRefNo { get; set; }
        public string wCurrCode { get; set; }
        public decimal? wAmount { get; set; }
        public decimal? wAmount_ToNew { get; set; }
        public int wCreditDay { get; set; }
        public string wPenaltyRate { get; set; }
        public string wRemark { get; set; }
        public string wGuarantorCodeIn { get; set; }
        public string wChqCodeIn { get; set; }
        public string wStatus { get; set; }
        public DateTime? wLastSettleDate { get; set; }
        public decimal? wTotSetAmt { get; set; }
        public string wReferRID { get; set; }
        public string wLinkRefNo { get; set; }
        public string wPeriodCodeIn { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wReturnType { get; set; }
        public long? wAuthBy { get; set; }
        public string wConditionType { get; set; }
        public string wIsMthInterestIOU { get; set; }
        public string wAgentCodeInFroze { get; set; }
        public DateTime? wFrozeDt { get; set; }
        public decimal? wPenaltyRtnAmount { get; set; }
        public long? wPenaltyRtnRid { get; set; }
        public long? wCustomerRid { get; set; }
        public long? wVoidRid { get; set; }
        public string wIsVoid { get; set; }
        public decimal? wCageTotal { get; set; }
        public decimal? wGroupTotal { get; set; }
        public decimal? wGroupAllTotal { get; set; }
        public string wEliteCodeIn { get; set; }
        public int? wSettleCompNo { get; set; }
        public string wSPIOURefNo { get; set; }
        public string wBadDebt { get; set; }
        public decimal? wFxRate { get; set; }
        public decimal? wAmountHKD { get; set; }
        public decimal? wAmount_ToNewHKD { get; set; }
        public decimal? wTotSetAmtHKD { get; set; }
        public decimal? wPenaltyRtnAmountHKD { get; set; }
        public string wToken { get; set; }
        public string wIOUContractNo { get; set; }
        public string wIOUContractNoAgentCodeIn { get; set; }
        public string wCashIOUContractNo { get; set; }
        public string wSettleInstantTranNo { get; set; }
        public long? wImportCustRid { get; set; }
        public string wImportCustName { get; set; }
    }
}
