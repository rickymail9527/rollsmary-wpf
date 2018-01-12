using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentContactByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentContactByAgentCodeInResult> wLst { get; set; }
    }
}