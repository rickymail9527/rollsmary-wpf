using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentFollowHistoryRp : BaseListRp {

        [DataMember]
        public List<GetAgentFollowHistoryResult> wLst { get; set; }
    }
}