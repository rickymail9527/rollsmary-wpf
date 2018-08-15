using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetAgentSummary_PitPadRt : BaseRt {

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
