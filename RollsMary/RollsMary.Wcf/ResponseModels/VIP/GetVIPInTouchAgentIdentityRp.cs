
using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPInTouchAgentIdentityRp : BaseListRp {
        [DataMember]
        public List<GetVIPInTouchAgentIdentityResult> wLst { get; set; }

    }
}