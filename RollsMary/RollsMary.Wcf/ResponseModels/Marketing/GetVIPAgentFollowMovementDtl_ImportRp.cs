using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetVIPAgentFollowMovementDtl_ImportRp : BaseListRp {
        [DataMember]
        public List<GetVIPAgentFollowMovementDtl_ImportResult> wLst { get; set; }
    }
}