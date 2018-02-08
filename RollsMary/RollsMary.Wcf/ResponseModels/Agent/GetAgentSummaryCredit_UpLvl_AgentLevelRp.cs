using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummaryCredit_UpLvl_AgentLevelRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummaryCredit_UpLvl_AgentLevelResult> wLst { get; set; }
    }
}