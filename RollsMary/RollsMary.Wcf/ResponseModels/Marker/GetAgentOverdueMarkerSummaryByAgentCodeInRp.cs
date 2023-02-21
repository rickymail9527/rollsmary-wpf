using RollsMary.Data.DataContext.SUNERP.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentOverdueMarkerSummaryByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentOverdueMarkerSummaryByAgentCodeInResult> wLst { get; set; }
    }
}