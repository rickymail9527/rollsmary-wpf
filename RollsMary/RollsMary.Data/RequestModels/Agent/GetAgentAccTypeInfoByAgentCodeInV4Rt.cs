using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentAccTypeInfoByAgentCodeInV4Rt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
