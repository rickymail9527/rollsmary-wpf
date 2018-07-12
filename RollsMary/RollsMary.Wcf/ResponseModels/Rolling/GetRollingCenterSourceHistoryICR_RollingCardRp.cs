using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCenterSourceHistoryICR_RollingCardRp : BaseListRp {
        [DataMember]
        public List<GetRollingCenterSourceHistoryICR_RollingCardResult> wLst { get; set; }
    }
}