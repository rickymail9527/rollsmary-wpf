using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    public class GetAgentAuthList_AgentCodeRt : BaseListRt {
        [DataMember]
        public string pAgentCode { get; set; }
    }
}