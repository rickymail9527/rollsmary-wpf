using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentSummary_UpLvInfoRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_UpLvInfoResult> wLst { get; set; }
    }
}