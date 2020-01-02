using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentLevel_PitPadRp : BaseListRp {
        [DataMember]
        public List<GetAgentLevel_PitPadResult> wLst { get; set; }
    }
}