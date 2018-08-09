using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCenterSourceHistory_RollingCardRp : BaseListRp {
        [DataMember]
        public List<GetRollingCenterSourceHistory_RollingCardResult> wLst { get; set; }
    }
}