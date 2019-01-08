using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetAgent_MDMonthlyReportRp : BaseListRp {

        public List<GetAgent_MDMonthlyReportResult> wLst { get; set; }
    }
}