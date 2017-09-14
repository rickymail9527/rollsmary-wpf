using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetMDWinLossInfoRp : BaseListRp {

        public List<GetMDWinLossInfoResult> wLst { get; set; }
    }
}