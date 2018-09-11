using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentRelation_DisplayRp : BaseListRp {
        [DataMember]
        public List<GetAgentRelation_DisplayResult> wLst { get; set; }
    }
}