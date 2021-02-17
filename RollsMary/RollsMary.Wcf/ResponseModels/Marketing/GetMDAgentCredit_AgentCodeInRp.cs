using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetMDAgentCredit_AgentCodeInRp : BaseListRp {
        public List<GetMDAgentCredit_AgentCodeInResult> wLst { get; set; }
    }
}