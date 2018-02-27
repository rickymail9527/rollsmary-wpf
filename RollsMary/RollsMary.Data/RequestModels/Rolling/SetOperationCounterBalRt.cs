using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetOperationCounterBalRt : BaseListRt {

        [DataMember]
        public List<GetOperationCounterBalAuditResult> pData { get; set; }
    }
}