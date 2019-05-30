using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetRollingDailyShareRp : BaseListRp{
        [DataMember]
        public List<GetRollingDailyShareResult> wLst { get; set; }
    }
}