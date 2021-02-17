using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetIOUTranForRollingRefRp : BaseListRp {
        [DataMember]
        public List<GetIOUTranForRollingRefResult> wLst { get; set; }
    }
}