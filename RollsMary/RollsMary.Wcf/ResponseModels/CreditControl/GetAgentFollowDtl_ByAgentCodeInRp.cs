using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {
    [DataContract]
    public class GetAgentFollowDtl_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowDtl_ByAgentCodeInResult> wLst { get; set; }
    }
}
