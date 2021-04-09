using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCentreAgentRelateLogRp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreAgentRelateLogResult> wLst { get; set; }
    }
}