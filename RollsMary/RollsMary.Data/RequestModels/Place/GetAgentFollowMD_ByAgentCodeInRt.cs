

using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetAgentFollowMD_ByAgentCodeInRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
