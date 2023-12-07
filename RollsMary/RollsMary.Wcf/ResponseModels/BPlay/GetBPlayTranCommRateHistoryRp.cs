using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetBPlayTranCommRateHistoryRp : BaseListRp {
        [DataMember]
        public List<GetBPlayTranCommRateHistoryResult> wLst { get; set; }
    }
}