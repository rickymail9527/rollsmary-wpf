using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCenterDetailsLstRp : BaseListRp {
        [DataMember]
        public List<GetRollingCenterDetailsLstResult> wLst { get; set; }
    }
}