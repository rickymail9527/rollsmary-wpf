using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class SetBPlayTranCommRateHistoryRp : BaseListRp {
        [DataMember]
        public List<SetBPlayTranCommRateHistoryResult> wLst { get; set; }
    }
}