
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingBatchGuidByTranNoRp : BaseListRp {
        [DataMember]
        public List<GetRollingBatchGuidByTranNoResult> wLst { get; set; }
    }
}