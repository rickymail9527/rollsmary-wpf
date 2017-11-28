using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentFollowGroupDetailRp : BaseListRp {

        [DataMember]
        public List<GetAgentFollowGroupDetailResult> wLst { get; set; }
    }
}