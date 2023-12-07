
using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetKPITeamTargetLstRp : BaseListRp {
        [DataMember]
        public List<GetKPITeamTargetLstResult> wLst { get; set; }
    }
}