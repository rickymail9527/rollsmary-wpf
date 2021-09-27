using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCounterRollInfoRp : BaseListRp {
        [DataMember]
        public List<GetCounterRollInfoResult> wLst { get; set; }
    }
}