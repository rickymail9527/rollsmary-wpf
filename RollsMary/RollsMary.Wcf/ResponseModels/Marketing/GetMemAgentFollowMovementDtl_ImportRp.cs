using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarketingContext;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMemAgentFollowMovementDtl_ImportRp : BaseListRp {
        [DataMember]
        public List<GetMemAgentFollowMovementDtl_ImportResult> wLst { get; set; }
    }
}