using RollsMary.Share.Models;

namespace RollsMary.TeleBet.Model {
    public class TelebetModel : ModelBase {

        public long wCustomerRid { get; set; }

        public string wTelbCustomerID { get; set; }

        public string wCustCName { get; set; }

        public string wTelbCurrCode { get; set; }

        public string wChipCode { get; set; }

        public decimal wTelbBPlayRatio { get; set; }

        public long wSessionID { get; set; }

        public string wAgentCode { get; set; }

        public string wIsAddCapital { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public string wCustomerID { get; set; }

        public long wTelebetTranDtlRid { get; set; }

        public decimal wRatio { get; set; }
    }
}