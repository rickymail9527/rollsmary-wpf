using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetAgentProfileConditionSetByAgentCodeInRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
