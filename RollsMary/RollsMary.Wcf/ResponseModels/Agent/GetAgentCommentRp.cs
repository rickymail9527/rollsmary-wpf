using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentCommentRp : BaseListRp {
        [DataMember]
        public List<GetAgentCommentResult> wLst { get; set; }
    }
}