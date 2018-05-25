using RollsMary.Data.DataContext.MarketingContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetAgent_MDMonthlyReportRp : BaseListRp {

        public List<GetAgent_MDMonthlyReportResult> wLst { get; set; }
    }
}