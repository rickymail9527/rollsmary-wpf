using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTeamMemberList_MarketingRp : BaseListRp {
        [DataMember]
        public List<GetTeamMemberList_MarketingResult> wLst { get; set; }
    }
}