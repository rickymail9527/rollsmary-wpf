using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetTeamMemberList_AgentRp : BaseListRp {

        [DataMember]
        public List<GetTeamMemberList_AgentResult> wLst { get; set; }
    }
}