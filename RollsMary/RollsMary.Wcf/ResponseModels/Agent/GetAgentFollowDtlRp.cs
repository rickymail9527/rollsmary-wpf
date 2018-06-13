using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentFollowDtlRp : BaseListRp {

        [DataMember]
        public List<GetAgentFollowDtlResult> wLst { get; set; }
    }
}