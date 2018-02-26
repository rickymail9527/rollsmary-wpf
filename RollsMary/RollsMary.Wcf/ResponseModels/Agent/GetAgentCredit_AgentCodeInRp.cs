using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentCredit_AgentCodeInRp:BaseListRp {
        [DataMember]
        public List<GetAgentCredit_AgentCodeInResult> wLst { get; set; }
    }
}