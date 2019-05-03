using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCenterSourceHistoryRp : BaseListRp {
        [DataMember]
        public List<GetRollingCenterSourceHistoryResult> wLst { get; set; }
    }
}