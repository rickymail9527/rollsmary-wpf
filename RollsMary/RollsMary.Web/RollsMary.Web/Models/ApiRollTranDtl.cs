using System;

namespace RollsMary.Web.Models {
    /// <summary>
    ///  Rollex To Rollex Api Class - 4. RollTranDtl(eRollTranDtl)
    /// </summary>
    public class ApiVwRollTranDtl : ApiRollTranDtl {
        public decimal? wRollTranRolling { get; set; }
        public decimal? wCashAmt { get; set; }
        public decimal? wCapitalAmt { get; set; }
        public decimal? wIOUAmt { get; set; }
        public decimal? wCIOUAmt { get; set; }
        public decimal? wCashRatioAmt { get; set; }
        public decimal? wCapitalRatioAmt { get; set; }
        public decimal? wIOURatioAmt { get; set; }
        public decimal? wCIOURatioAmt { get; set; }
        public decimal? wCashRatio { get; set; }
        public decimal? wCapitalRatio { get; set; }
        public decimal? wIOURatio { get; set; }
        public decimal? wCIOURatio { get; set; }
        public long? wCashAmtImportRid { get; set; }
        public long? wCapitalAmtImportRid { get; set; }
        public long? wIOUAmtImportRid { get; set; }
        public long? wCIOUAmtImportRid { get; set; }
        public long? wRollTranImportRid { get; set; }
    }

    public class ApiRollTranDtl : ApiBaseAgent {
        public string wTranNo { get; set; }
        public int wSeqNo { get; set; }
        public DateTime? wDate { get; set; }
        public string wShift { get; set; }
        public string wPeriodCodeIn { get; set; }
        public DateTime wRollDateTime { get; set; }
        public string wCashType { get; set; }
        public decimal wRolling { get; set; }
        public decimal wDailyBal { get; set; }
        public decimal wMthBal { get; set; }
        public string wRemark { get; set; }
        public string wSetType { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public int? wPrtPage { get; set; }
        public int? wPrtRow { get; set; }
        public decimal? wRollTranBal { get; set; }
        public string wIOURefNo { get; set; }
        public string wSettleInstantTranNo { get; set; }
        public string wYear { get; set; }
        public string wMonth { get; set; }
        public decimal? wCageDailyBal { get; set; }
        public decimal? wCageMthBal { get; set; }
        public string wCurrCode { get; set; }
        public decimal wFxRate { get; set; }
    }
}
