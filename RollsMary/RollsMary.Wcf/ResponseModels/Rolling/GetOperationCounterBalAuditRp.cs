using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetOperationCounterBalAuditRp : BaseListRp {
        [DataMember]
        public List<GetOperationCounterBalAuditResult> wLst { get; set; }
    }
}