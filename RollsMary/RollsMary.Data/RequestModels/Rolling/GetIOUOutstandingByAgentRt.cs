using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetIOUOutstandingByAgentRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public char pShowSubsidiary { get; set; }
    }
}
