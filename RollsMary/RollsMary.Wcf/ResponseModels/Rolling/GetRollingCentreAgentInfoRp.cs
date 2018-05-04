
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCentreAgentInfoRp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreAgentInfoResult> wLst { get; set; }
    }
}