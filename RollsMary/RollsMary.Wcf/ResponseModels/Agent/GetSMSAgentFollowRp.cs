using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetSMSAgentFollowRp : BaseListRp {

        [DataMember]
        public List<GetSMSAgentFollowResult> wLst { get; set; }
    }
}