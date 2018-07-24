using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentFollowRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowResult> wLst { get; set; }
    }
}