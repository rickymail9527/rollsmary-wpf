using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetMDWinLossMthDtlRp : BaseListRp {

        public List<GetMDWinLossMthDtlResult> wLst { get; set; }
    }
}