using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentCredit_AgentSummaryRp : BaseListRp {

        [DataMember]
        public List<GetAgentCredit_AgentSummaryResult> wLst { get; set; }
    }
}