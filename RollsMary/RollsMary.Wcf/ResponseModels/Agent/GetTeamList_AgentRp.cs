using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetTeamList_AgentRp : BaseListRp {

        [DataMember]
        public List<GetTeamList_AgentResult> wLst { get; set; }
    }
}