using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCenterLstRp : BaseListRp {
        [DataMember]
        public List<GetRollingCenterLstResult> wLst { get; set; }
    }
}