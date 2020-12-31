using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetRollingDailyDynamicRp : BaseListRp {
        [DataMember]
        public List<GetRollingDailyDynamicResult> wLst { get; set; }
    }
}