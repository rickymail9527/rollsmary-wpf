using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    [DataContract]
    public class GetAgentSelfTotalAmtByAgentCodeInRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
