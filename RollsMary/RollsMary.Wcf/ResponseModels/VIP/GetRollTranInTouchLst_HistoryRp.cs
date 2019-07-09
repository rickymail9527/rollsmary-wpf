using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetRollTranInTouchLst_HistoryRp : BaseListRp {
        [DataMember]
        public List<GetRollTranInTouchLst_HistoryResult> wLst { get; set; }

    }
}