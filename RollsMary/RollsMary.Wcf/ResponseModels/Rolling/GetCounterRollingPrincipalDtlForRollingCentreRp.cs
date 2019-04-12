using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetCounterRollingPrincipalDtlForRollingCentreRp : BaseListRp {

        [DataMember]
        public List<GetCounterRollingPrincipalDtlForRollingCentreResult> wLst { get; set; }
    }
}