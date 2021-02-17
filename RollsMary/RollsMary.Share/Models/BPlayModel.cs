namespace RollsMary.Share.Models {
    public class BPlayModel : ModelBase {

        public long pBPlayTranRID { get; set; }

        public bool pCanExchange { get; set; }

        public string wSessionIDStr { get; set; }

        public long wSessionID { get; set; }

        public long wTelebetRowID { get; set; }

        public long wCustomerRID { get; set; }

        public decimal wAmount { get; set; }

        public long wTelebetTranDtlRowID { get; set; }

        public string wFmFunctionCd { get; set; }

        public string wRefNo { get; set; }

        public long wBPlayTranRID { get; set; }

        public string wCurrCode { get; set; }

        public decimal wCapital { get; set; }

        public decimal wRatio { get; set; }

        public string wSourceCurrCode { get; set; }

        public string wIsAddCapital { get; set; }

        public string wChipCode { get; set; }

        public long wPitRequestRID { get; set; }
    }
}