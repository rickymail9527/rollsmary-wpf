using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentTypeLabelEliteRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
