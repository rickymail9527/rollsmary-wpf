using RollsMary.Data.DataContext.SUNERP.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetAgentProfileConditionSetByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileConditionSetByAgentCodeInResult> wLst { get; set; }
    }
}