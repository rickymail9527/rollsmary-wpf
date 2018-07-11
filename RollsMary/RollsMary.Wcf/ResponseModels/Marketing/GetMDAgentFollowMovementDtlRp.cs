using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementDtlRp : BaseListRp {
        [DataMember]
        public List<GetMDAgentFollowMovementDtlResult> wLst { get; set; }
    }
}