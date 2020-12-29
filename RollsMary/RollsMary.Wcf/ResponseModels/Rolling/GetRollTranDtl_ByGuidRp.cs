using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetRollTranDtl_ByGuidRp : BaseListRp {
        [DataMember]
        public List<GetRollTranDtl_ByGuidResult> wLst { get; set; }
    }
}
