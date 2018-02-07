using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetCounterBalRt : BaseListRt {

        [DataMember]
        public List<GetCounterBalAuditResult> pData { get; set; }
    }
}