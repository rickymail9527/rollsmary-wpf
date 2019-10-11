
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCentreExchangeLogRp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreExchangeLogResult> wLst { get; set; }
    }
}