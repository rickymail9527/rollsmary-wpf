using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetTeamList_MarketingRp : BaseListRp {
        [DataMember]
        public List<GetTeamList_MarketingResult> wLst { get; set; }
    }
}