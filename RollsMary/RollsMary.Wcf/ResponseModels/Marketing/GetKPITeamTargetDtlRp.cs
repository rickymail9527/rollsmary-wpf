
using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetKPITeamTargetDtlRp : BaseListRp {
        [DataMember]
        public List<GetKPITeamTargetDtlResult> wLst { get; set; }
    }
}