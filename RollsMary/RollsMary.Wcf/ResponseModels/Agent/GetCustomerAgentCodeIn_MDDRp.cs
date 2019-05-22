using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetCustomerAgentCodeIn_MDDRp : BaseListRp {
        [DataMember]
        public List<GetCustomerAgentCodeIn_MDDResult> wLst { get; set; }
    }
}