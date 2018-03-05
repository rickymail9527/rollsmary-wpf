using RollsMary.Share.Models;

namespace RollsMary.Base.Model {
    public class TelebetGroupMarkerModel : ModelBase {
        public long pTelebetSessionID { get; set; }
        public long pTelebetRid { get; set; }
        public long pCustomerRID { get; set; }
        public string pTelbType { get; set; }
        public string pTelbCustomerID { get; set; }
        public string pExtNo { get; set; }
        public string pCreditType { get; set; }
        public decimal pAmount { get; set; }

    }
}
