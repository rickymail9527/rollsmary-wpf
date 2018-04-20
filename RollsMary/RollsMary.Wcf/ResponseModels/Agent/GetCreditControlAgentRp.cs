using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetCreditControlAgentRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentResult> wLst { get; set; }
    }
}