using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetCustomerAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetCustomerAgentCodeInResult> wLst { get; set; }
    }
}