using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class GetAgentFollowDtl_ByAgentCodeInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }
}
