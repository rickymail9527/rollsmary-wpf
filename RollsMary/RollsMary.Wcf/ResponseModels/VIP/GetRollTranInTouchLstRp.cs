using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetRollTranInTouchLstRp : BaseListRp {
        [DataMember]
        public List<GetRollTranInTouchLstResult> wLst { get; set; }

    }
}