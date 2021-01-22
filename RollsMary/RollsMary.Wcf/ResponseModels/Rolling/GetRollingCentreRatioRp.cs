
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCentreRatioRp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreRatioResult> wLst { get; set; }
    }
}