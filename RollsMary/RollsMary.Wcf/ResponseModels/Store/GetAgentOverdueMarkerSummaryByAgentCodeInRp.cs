using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetAgentOverdueMarkerSummaryByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentOverdueMarkerSummaryByAgentCodeInResult> wLst { get; set; }
    }
}