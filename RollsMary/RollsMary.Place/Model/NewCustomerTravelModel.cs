using RollsMary.Share.Models;
using System;

namespace RollsMary.Place.Model {
    public class NewCustomerTravelModel : ModelBase {

        public string pAgentCodeIn { get; set; }

        public string pAgentDisplay { get; set; }

        public string pTranNo { get; set; }

        public long pRowTranRid { get; set; }

        public int pCompNo { get; set; }

        public string pCageCodeIn { get; set; }
        public DateTime? pStartTime { get; set; }
        public DateTime? pEndTime { get; set; }
        public string pLocationGrp { get; set; }

    }
}
