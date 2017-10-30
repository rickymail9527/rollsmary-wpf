using RollsMary.Share.Models;

namespace RollsMary.Place.Model {
    public class NewCustomerTravelModel : ModelBase {

        public string pAgentCodeIn { get; set; }

        public string pAgentDisplay { get; set; }

        public string pTranNo { get; set; }

        public long pRowTranRid { get; set; }

        public int pCompNo { get; set; }

        public string pCageCodeIn { get; set; }

    }
}
