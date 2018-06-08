using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetTeamMemberListByAgentRp : BaseListRp {

        [DataMember]
        public List<GetTeamMemberListByAgentResult> wLst { get; set; }
    }
}