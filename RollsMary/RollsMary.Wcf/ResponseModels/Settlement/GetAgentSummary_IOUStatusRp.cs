using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetAgentSummary_IOUStatusRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_IOUStatusResult> wLst { get; set; }
    }
}