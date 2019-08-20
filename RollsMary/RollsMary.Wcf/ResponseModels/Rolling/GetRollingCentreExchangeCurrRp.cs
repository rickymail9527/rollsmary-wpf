
using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetRollingCentreExchangeCurrRp : BaseListRp {
        [DataMember]
        public List<GetRollingCentreExchangeCurrResult> wLst { get; set; }
    }
}