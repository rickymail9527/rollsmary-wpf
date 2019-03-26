using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCompSummaryTotalRp : BaseListRp {
        [DataMember]
        public List<GetCompSummaryTotalResult> wLst { get; set; }
    }
}