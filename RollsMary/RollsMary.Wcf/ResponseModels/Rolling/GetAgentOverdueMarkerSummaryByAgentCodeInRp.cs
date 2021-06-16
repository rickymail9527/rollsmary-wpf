using RollsMary.Data.DataContext.SUNERP.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetAgentOverdueMarkerSummaryByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentOverdueMarkerSummaryByAgentCodeInResult> wLst { get; set; }
    }
}