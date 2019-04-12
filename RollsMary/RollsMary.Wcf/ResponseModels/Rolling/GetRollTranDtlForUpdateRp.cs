using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollTranDtlForUpdateRp : BaseListRp {
        [DataMember]
        public List<GetRollTranDtlForUpdateResult> wLst { get; set; }
    }
}