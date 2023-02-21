using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPServiceListRp : BaseListRp {
        [DataMember]
        public List<GetVIPServiceListResult> wLst { get; set; }

    }
}