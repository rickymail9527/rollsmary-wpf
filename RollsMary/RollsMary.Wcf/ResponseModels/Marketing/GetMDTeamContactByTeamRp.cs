using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetMDTeamContactByTeamRp : BaseListRp {
        [DataMember]
        public List<GetMDTeamContactByTeamResult> wLst { get; set; }
    }
}