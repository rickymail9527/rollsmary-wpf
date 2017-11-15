using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentSummary_BAmountByCurrCodeRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_BAmountByCurrCodeResult> wLst { get; set; }
    }
}