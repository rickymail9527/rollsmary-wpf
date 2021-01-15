using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCompSummaryRp : BaseListRp {
        [DataMember]
        public List<GetCompSummaryResult> wLst { get; set; }
    }
}