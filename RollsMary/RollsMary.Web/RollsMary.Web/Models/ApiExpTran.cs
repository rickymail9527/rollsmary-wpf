using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class -5.ExpTran(eExpTran)
    /// </summary>
    public class ApiExpTran : ApiBaseAgent {

        public string wTranNo { get; set; }
        public DateTime? wDate { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public string wShift { get; set; }
        public string wCardCodeIn { get; set; }
        public string wCustName { get; set; }
        public string wShopName { get; set; }
        public string wExpTypeCode { get; set; }
        public string wExpTargetCode { get; set; }
        public string wExpCode { get; set; }
        public string wExpSubCode1 { get; set; }
        public string wCurCode { get; set; }
        public string wRoomNo { get; set; }
        public string wRoomCfmCode { get; set; }
        public DateTime? wRoomBookDt { get; set; }
        public DateTime? wRoomCheckInDt { get; set; }
        public DateTime? wRoomDeptDt { get; set; }
        public int? wNight { get; set; }
        public int? wUnit { get; set; }
        public decimal? wPrice { get; set; }
        public decimal? wRoomExpAmt { get; set; }
        public decimal? wAmount { get; set; }
        public string wExpLocation { get; set; }
        public string wVoucherNo { get; set; }
        public DateTime? wVoucherDt { get; set; }
        public string wRemark { get; set; }
        public string wPeriodCodeIn { get; set; }
        public string wExpType { get; set; }
        public string wExpGroup { get; set; }
        public string wDeductType { get; set; }
        public int? wPrtPage { get; set; }
        public int? wPrtRow { get; set; }
        public decimal? wTotSetAmt { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public long? wRefRid { get; set; }
        public string wReferId { get; set; }
        public string wExpSite { get; set; }
        public string wReferUpdBy { get; set; }
        public string wEliteCodeIn { get; set; }
        public string wSettleInstantTranNo { get; set; }
        public string wIsAdj { get; set; }
        public string wForeignTranRefNo { get; set; }
    }
}
