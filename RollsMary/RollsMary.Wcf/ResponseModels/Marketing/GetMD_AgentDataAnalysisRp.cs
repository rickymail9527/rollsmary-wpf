using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMD_AgentDataAnalysisRp:BaseListRp {
        [DataMember]
        public List<GetMD_AgentDataAnalysisResult> wLst { get; set; }
    }
}