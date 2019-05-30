using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementDtl_ImportV2Rp : BaseListRp {
        [DataMember]
        public List<GetMDAgentFollowMovementDtl_ImportV2Result> wLst { get; set; }
    }
}
