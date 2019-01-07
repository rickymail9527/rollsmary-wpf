using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetEAgentMDOtherInfoRp : BaseListRp {

        public List<GetEAgentMDOtherInfoResult> wLst { get; set; }
    }
}