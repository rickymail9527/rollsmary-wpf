using RollsMary.Share.Models;

namespace RollsMary.Base.Model {
    public class TelebetRollingRequestModel : ModelBase {


        public string wTranNo { get; set; }
        public long wCustomerRid { get; set; }
        public string wTelbCustomerID { get; set; }
        public long wRollTranRid { get; set; }
        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }
        public string wChipCode { get; set; }
        public string wCardCode { get; set; }
        public string wAgentCodeIn { get; set; }



    }
}
