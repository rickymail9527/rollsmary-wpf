using System;

namespace RollsMary.Web.Models {

    public partial class ApiChipTran {

    }
    /// <summary>
    ///  Rollex To Rollex Api Class - 6.ChipTran(eChipTran)
    ///  wType = 'I' 存單, wType = 'B'存卡
    /// </summary>
    public partial class ApiChipTran : ApiBaseAgent {

        public DateTime wDate { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wShift { get; set; }
        public DateTime wOrgDate { get; set; }
        public string wCounter { get; set; }
        public string wTranType { get; set; }
        public string wDepositor { get; set; }
        public string wRefNo { get; set; }
        public string wChipCode { get; set; }
        public decimal wCashChip { get; set; }
        public decimal wNNChip { get; set; }
        public decimal? wCashChip_ToNew { get; set; }
        public decimal? wNNChip_ToNew { get; set; }
        public string wStoreType { get; set; }
        public string wType { get; set; }
        public string wRemark { get; set; }
        public string wStatus { get; set; }
        public DateTime? wLastSettleDate { get; set; }
        public decimal? wTotSetAmt_Cash { get; set; }
        public decimal? wTotSetAmt_NN { get; set; }
        public string wPeriodCodeIn { get; set; }
        public int? wPrtPage { get; set; }
        public int? wPrtRow { get; set; }
        public string wLinkRefNo { get; set; }
        public string wGuid { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public decimal? wGrpTotAmt_Cash { get; set; }
        public string wIsInternal { get; set; }
        public string wIsInterest { get; set; }
        public string wInterestYearMth { get; set; }
        public long? wAuthBy { get; set; }
        public string wIOURefNo { get; set; }
        public string wGuidType { get; set; }
        public long? wCustomerRid { get; set; }
        public string wSettleInstantTranNo { get; set; }
        public string wCurrCode { get; set; }
        public decimal? wFxRate { get; set; }
        public long? wMonthlyRowID { get; set; }
        public string wToken { get; set; }
        public long? wImportCustRid { get; set; }
        public string wImportCustName { get; set; }
    }
}
