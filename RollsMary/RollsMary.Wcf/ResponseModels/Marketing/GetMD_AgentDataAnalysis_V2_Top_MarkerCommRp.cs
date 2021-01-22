

using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp : BaseListRp {
        [DataMember]
        public List<GetMD_AgentDataAnalysis_V2_Top_MarkerCommResult> wLst { get; set; }
    }
}