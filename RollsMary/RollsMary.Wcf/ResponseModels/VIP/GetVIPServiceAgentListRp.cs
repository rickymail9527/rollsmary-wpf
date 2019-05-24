
using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    public class GetVIPServiceAgentListRp : BaseListRp {
        [DataMember]
        public List<GetVIPServiceAgentListResult> wLst { get; set; }

    }
}