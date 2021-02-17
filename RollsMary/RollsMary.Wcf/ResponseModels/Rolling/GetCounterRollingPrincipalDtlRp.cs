using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetCounterRollingPrincipalDtlRp : BaseListRp {

        [DataMember]
        public List<GetCounterRollingPrincipalDtlResult> wLst { get; set; }
    }
}