using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetAgentTripListByRollInTimeRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime? pRollInTime { get; set; }

        [DataMember]
        public long pRollTranRowID { get; set; }
    }
}
