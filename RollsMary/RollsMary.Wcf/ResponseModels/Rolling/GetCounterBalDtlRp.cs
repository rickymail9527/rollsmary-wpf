using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCounterBalDtlRp : BaseListRp {
        [DataMember]
        public List<GetCounterBalDtlResult> wLst { get; set; }
    }
}