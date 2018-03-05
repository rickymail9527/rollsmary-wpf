using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCompSummaryTotal_AppsPayRp : BaseListRp {
        [DataMember]
        public List<GetCompSummaryTotal_AppsPayResult> wLst { get; set; }
    }
}