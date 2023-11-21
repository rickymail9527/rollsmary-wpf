using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovementDtl_ImportRp : BaseListRp {
        [DataMember]
        public List<GetMDAgentFollowMovementDtl_ImportResult> wLst { get; set; }
    }
}