using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollTranForUpdateByCageRp : BaseListRp {
        [DataMember]
        public List<GetRollTranForUpdateByCageResult> wLst { get; set; }
    }
}