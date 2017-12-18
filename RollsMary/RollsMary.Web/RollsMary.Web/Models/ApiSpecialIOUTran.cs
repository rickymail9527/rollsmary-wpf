using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class - 3.SpecialIOUTran(eSpecialIOUTran)
    /// </summary>
    public class ApiSpecialIOUTran : ApiBaseAgent {
        public DateTime wDate { get; set; }
        public DateTime? wLoanDateTime { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public DateTime? wInputDateTime { get; set; }
        public DateTime? wCheckOutDateTime { get; set; }
        public string wShift { get; set; }
        public string wCounter { get; set; }
        public string wType { get; set; }
        public string wTranType { get; set; }
        public string wIOUType { get; set; }
        public string wSite { get; set; }
        public string wBetLocation { get; set; }
        public string wAgentCodeInRoll { get; set; }
        public string wAgentCodeInFroze { get; set; }
        public string wAgentStaff { get; set; }
        public string wGuarantorCodeIn { get; set; }
        public long? wCustomerRid { get; set; }
        public DateTime? wOrgDate { get; set; }
        public string wRefNo { get; set; }
        public string wCurrCode { get; set; }
        public decimal? wFxRate { get; set; }
        public decimal? wAmountForeign { get; set; }
        public decimal? wAmount { get; set; }
        public int wCreditDay { get; set; }
        public decimal wPenaltyRate { get; set; }
        public string wRemark { get; set; }
        public string wChqCodeIn { get; set; }
        public string wStatus { get; set; }
        public DateTime? wLastSettleDate { get; set; }
        public decimal? wTotSetAmt { get; set; }
        public string wReferRID { get; set; }
        public string wLinkRefNo { get; set; }
        public string wPeriodCodeIn { get; set; }
        public string wReturnType { get; set; }
        public string wConditionType { get; set; }
        public string wIsMthInterestIOU { get; set; }
        public decimal? wPenaltyRtnAmount { get; set; }
        public long? wPenaltyRtnRid { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public DateTime? wFrozeDt { get; set; }
        public long? wAuthBy { get; set; }
        public decimal? wGroupTotal { get; set; }
        public decimal? wGroupAllTotal { get; set; }
        public string wIsVoid { get; set; }
        public long? wVoidRid { get; set; }
        public int? wSettleCompNo { get; set; }
        public string wBadDebt { get; set; }
        public string wOperateRefNo { get; set; }
        public string wForeignRefNo { get; set; }
        public string wForeignTourNo { get; set; }
        public string wSettleCurrCode { get; set; }
        public decimal? wFxRateHKD { get; set; }
        public decimal? wAmountHKD { get; set; }
        public decimal? wTotSetAmtHKD { get; set; }
        public string wToken { get; set; }
        public long? wImportCustRid { get; set; }
        public string wImportCustName { get; set; }
    }
}
