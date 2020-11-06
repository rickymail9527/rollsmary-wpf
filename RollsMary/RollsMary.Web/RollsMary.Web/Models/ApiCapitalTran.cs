using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class - 7.CapitalTran(eCapitalTran)
    /// wType = 'F' 凍結單, wType = 'M' 月息單
    /// </summary>
    public class ApiCapitalTran : ApiBaseAgent {
        public DateTime wDate { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wShift { get; set; }
        public DateTime wOrgDate { get; set; }
        public string wTranType { get; set; }
        public string wDepositor { get; set; }
        public string wRefNo { get; set; }
        public string wChipCode { get; set; }
        public decimal wAmount { get; set; }
        public decimal? wAmount_ToNew { get; set; }
        public short? wDayIssueInterest { get; set; }
        public string wType { get; set; }
        public string wRemark { get; set; }
        public string wStatus { get; set; }
        public DateTime? wLastSettleDate { get; set; }
        public decimal wTotSetAmt { get; set; }
        public decimal wGrpTotAmt { get; set; }
        public string wPeriodCodeIn { get; set; }
        public int wPrtPage { get; set; }
        public int wPrtRow { get; set; }
        public string wLinkRefNo { get; set; }
        public string wGuid { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wIsInternal { get; set; }
        public string wIsInterest { get; set; }
        public string wInterestYearMth { get; set; }
        public long? wAuthBy { get; set; }
        public long? wCustomerRid { get; set; }
        public decimal? wRate { get; set; }
        public string wIsIncludeCredit { get; set; }
        public long? wVoidRid { get; set; }
        public string wIsVoid { get; set; }
        public long? wIOURid { get; set; }
        public string wIOUType { get; set; }
        public string wIOURefNo { get; set; }
        public string wFreezeType { get; set; }
        public string wOperateRefNo { get; set; }
        public string wForeignRefNo { get; set; }
        public string wForeignTourNo { get; set; }
        public string wCurrCode { get; set; }
        public decimal? wFxRate { get; set; }
        public decimal? wAmountHKD { get; set; }
        public decimal? wAmount_ToNewHKD { get; set; }
        public decimal? wTotSetAmtHKD { get; set; }
        public decimal? wGrpTotAmtHKD { get; set; }
        public string wToken { get; set; }
        public string wMType { get; set; }
        public long? wImportCustRid { get; set; }
        public string wImportCustName { get; set; }
    }
}
