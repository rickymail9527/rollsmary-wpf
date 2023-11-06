
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCentreAgentIOURp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreAgentIOUResult> wLst { get; set; }
    }
}