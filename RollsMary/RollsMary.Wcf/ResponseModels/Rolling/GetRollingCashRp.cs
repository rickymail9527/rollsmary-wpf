using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetRollingCashRp : BaseListRp {

        [DataMember]
        public List<GetRollingCashResult> wLst { get; set; }
    }
}