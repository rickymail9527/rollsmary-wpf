using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetMDTeamContactRp : BaseListRp {
        [DataMember]
        public List<GetMDTeamContactResult> wLst { get; set; }
    }
}