using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class SetBPlayTranCommRateHistoryRt : BaseListRt {
        [DataMember]
        public List<GetBPlayTranCommRateHistoryResult> pLst { get; set; }
    }
}
