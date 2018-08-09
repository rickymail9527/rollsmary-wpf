using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetIOUTranForRollingUpdateRp : BaseListRp {
        [DataMember]
        public List<GetIOUTranForRollingUpdateResult> wLst { get; set; }
    }
}