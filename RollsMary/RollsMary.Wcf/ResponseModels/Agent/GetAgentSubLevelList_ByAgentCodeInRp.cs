using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSubLevelList_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentSubLevelList_ByAgentCodeInResult> wLst { get; set; }
    }
}