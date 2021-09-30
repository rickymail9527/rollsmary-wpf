using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentSummary_RollingMonthLstRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_RollingMonthLstResult> wLst { get; set; }
    }
}