using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAccountTypeTranListRp : BaseListRp {
        [DataMember]
        public List<GetAgentAccountTypeTranListResult> wLst { get; set; }
    }
}