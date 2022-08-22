using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetRollingCentreSpecialRatioCheckRp : BaseListRp {

        [DataMember]
        public List<GetRollingCentreSpecialRatioCheckResult> wLst { get; set; }
    }
}