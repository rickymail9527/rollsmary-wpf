using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAuthAccessLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentAuthAccessLstResult> wLst { get; set; }
    }
}