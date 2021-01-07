using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetEAgentMDCompInfoRp : BaseListRp {

        public List<GetEAgentMDCompInfoResult> wLst { get; set; }
    }
}