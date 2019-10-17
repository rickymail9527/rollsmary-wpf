using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentIdentityLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentIdentityLstResult> wLst { get; set; }
    }
}