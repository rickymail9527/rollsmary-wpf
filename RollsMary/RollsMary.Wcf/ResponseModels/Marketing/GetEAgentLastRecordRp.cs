using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetEAgentLastRecordRp : BaseListRp {

        public List<GetEAgentLastRecordResult> wLst { get; set; }
    }
}