using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentChipSummary_AmountByCurrCodeRp : BaseListRp {
        [DataMember]
        public List<GetAgentChipSummary_AmountByCurrCodeResult> wLst { get; set; }
    }
}