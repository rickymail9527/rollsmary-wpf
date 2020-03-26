using RollsMary.Data.DataContext.SUNERP.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetBlackListInfoByMatchKeyRp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyResult> wLst { get; set; }
    }
}