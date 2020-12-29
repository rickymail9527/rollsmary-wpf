using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPRollTranRp : BaseListRp {
        [DataMember]
        public List<GetVIPRollTranResult> wLst { get; set; }

    }
}