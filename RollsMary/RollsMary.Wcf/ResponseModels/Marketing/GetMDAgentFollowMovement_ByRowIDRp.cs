using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMDAgentFollowMovement_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetMDAgentFollowMovement_ByRowIDResult> wLst { get; set; }
    }
}