using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    public class GetMD_AgentDataAnalysis_V2_AppointDinnerRp : BaseListRp {
        [DataMember]
        public List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> wLst { get; set; }
    }
}