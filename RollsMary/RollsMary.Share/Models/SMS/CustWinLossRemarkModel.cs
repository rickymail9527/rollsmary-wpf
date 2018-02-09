using System;

namespace RollsMary.Share.Models.SMS {

    public class CustWinLossRemarkModel {
        public long RowID { get; set; }
        public long wCustWinLossTranRID { get; set; }
        public string wRemarkType { get; set; }
        public string wAction { get; set; }
        public decimal wAmt { get; set; }
        public string wAmtType { get; set; }
        public short? wSeqNo { get; set; }
        public DateTime? wUpdDt { get; set; }
        public DateTime? wDate { get; set; }
        public char wIsAddCapital { get; set; }
    }
}