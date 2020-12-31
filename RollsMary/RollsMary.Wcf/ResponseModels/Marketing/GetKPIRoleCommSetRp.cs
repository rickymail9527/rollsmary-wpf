using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetKPIRoleCommSetRp : BaseListRp {

        public List<GetKPIRoleCommSetResult> wLst { get; set; }
    }
}