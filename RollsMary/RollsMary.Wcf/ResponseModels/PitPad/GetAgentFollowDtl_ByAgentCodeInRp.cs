using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentFollowDtl_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowDtl_ByAgentCodeInResult> wLst { get; set; }
    }
}