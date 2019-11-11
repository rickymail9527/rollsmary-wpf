using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentUpLvlAccountTypeByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentUpLvlAccountTypeByAgentCodeInResult> wLst { get; set; }
    }
}