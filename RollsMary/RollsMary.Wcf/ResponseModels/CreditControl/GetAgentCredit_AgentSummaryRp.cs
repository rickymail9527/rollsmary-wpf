using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentCredit_AgentSummaryRp : BaseListRp {

        [DataMember]
        public List<GetAgentCredit_AgentSummaryResult> wLst { get; set; }
    }
}