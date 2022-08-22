using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentPointExpCreditRp : BaseListRp {

        [DataMember]
        public List<GetAgentPointExpCreditResult> wLst { get; set; }
    }
}