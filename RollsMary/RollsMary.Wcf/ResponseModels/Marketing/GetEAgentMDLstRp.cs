using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetEAgentMDLstRp : BaseListRp {

        public List<GetEAgentMDLstResult> wLst { get; set; }
    }
}