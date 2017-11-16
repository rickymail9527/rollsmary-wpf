using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollTranDtlRatioRp : BaseListRp {
        [DataMember]
        public List<GetRollTranDtlRatioResult> wLst { get; set; }
    }
}