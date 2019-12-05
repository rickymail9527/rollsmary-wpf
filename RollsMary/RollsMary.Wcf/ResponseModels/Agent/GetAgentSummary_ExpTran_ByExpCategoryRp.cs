using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetAgentSummary_ExpTran_ByExpCategoryRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> wLst { get; set; }
    }
}