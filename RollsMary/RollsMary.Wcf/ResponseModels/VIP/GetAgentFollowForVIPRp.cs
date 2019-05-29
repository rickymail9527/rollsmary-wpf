using RollsMary.Data.DataContext.VIPContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetAgentFollowForVIPRp : BaseRp {
        [DataMember]
        public List<GetAgentFollowForVIPResult> wLst { get; set; }
    }
}