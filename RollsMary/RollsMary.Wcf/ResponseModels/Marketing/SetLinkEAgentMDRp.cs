using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class SetLinkEAgentMDRp : BaseListRp {

        public List<SetLinkEAgentMDResult> wResult { get; set; }
    }
}