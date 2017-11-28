using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementRp : BaseListRp {
        [DataMember]
        public List<GetMDAgentFollowMovementResult> wLst { get; set; }
    }
}