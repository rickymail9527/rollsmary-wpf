using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetAgentFollowByIsCommRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowByIsCommResult> wLst { get; set; }
    }
}