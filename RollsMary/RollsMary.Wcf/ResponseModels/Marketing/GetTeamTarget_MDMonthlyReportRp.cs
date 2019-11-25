using RollsMary.Data.DataContext.MarketingContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetTeamTarget_MDMonthlyReportRp : BaseListRp {

        public List<GetTeamTarget_MDMonthlyReportResult> wLst { get; set; }
    }
}