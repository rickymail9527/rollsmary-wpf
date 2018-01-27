using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentSummaryCredit_OverdueCntRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummaryCredit_OverdueCntResult> wLst { get; set; }
    }
}