using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCounterRollingRollTranRp : BaseListRp {
        [DataMember]
        public List<GetCounterRollingRollTranResult> wLst { get; set; }
    }
}