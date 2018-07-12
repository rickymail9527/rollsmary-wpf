using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetEAgentMDInfoRp : BaseListRp {

        public List<GetEAgentMDInfoResult> wLst { get; set; }
    }
}