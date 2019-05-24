using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_CapitalTran_DtlRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_CapitalTran_DtlResult> wLst { get; set; }
    }
}