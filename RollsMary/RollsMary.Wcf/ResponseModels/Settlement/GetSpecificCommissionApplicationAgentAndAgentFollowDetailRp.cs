using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp : BaseListRp {
        [DataMember]
        public List<GetSpecificCommissionApplicationAgentAndAgentFollowDetailResult> wLst { get; set; }
    }
}