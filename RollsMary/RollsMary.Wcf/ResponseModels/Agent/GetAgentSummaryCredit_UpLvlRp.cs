using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummaryCredit_UpLvlRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummaryCredit_UpLvlResult> wLst { get; set; }
    }
}