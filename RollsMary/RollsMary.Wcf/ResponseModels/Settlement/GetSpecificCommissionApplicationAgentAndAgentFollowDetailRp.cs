using RollsMary.Data.DataContext.SUNERP.SettlementDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp : BaseListRp {
        [DataMember]
        public List<GetSpecificCommissionApplicationAgentAndAgentFollowDetailResult> wLst { get; set; }
    }
}