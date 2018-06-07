using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetAgentMDTelRp : BaseListRp {

        public List<GetAgentMDTelResult> wLst { get; set; }
    }
}