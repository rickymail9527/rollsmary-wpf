using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentMeetUpRp : BaseListRp {
        [DataMember]
        public List<GetAgentMeetUpResult> wLst { get; set; }
    }
}