using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAccountTypeLabelRp : BaseListRp {

        [DataMember]
        public List<GetAgentAccountTypeLabelResult> wLst { get; set; }
    }
}