using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetUsrFilterRp : BaseListRp {

        public List<GetUsrFilterResult> wLst { get; set; }
    }
}