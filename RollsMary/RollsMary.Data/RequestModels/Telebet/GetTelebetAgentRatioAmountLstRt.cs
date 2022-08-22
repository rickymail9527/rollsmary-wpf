using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetAgentRatioAmountLstRt : BaseListRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
    }
}
