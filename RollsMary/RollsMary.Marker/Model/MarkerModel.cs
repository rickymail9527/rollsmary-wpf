using RollsMary.Share.Models;

namespace RollsMary.Marker.Model {
    public class MarkerModel : ModelBase {

        public Share.Global.Constants.MarkerType wMarkerType { get; set; }


        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public string wBPlayRefNo { get; set; }

        public long wCustomerRID { get; set; }

        public decimal wHoldAmt { get; set; }

        public decimal wMaxIOUHoldAmt { get; set; }

        public string wRollSource { get; set; }


        public long wTmpSessionID { get; set; }

        public string wSessionIDStr { get; set; }

        public long wSessionID { get; set; }

        public long wTelebetRowID { get; set; }

        public long wTelebetTranDtlRowID { get; set; }
        public string wRateType { get; set; }
        public string wSourceCurrCode { get; set; }

        public string wCapitalType { get; set; }

        public long wTelebetWalletRowID { get; set; }

        public string wRollingBatchGuid { get; set; }


    }
}
