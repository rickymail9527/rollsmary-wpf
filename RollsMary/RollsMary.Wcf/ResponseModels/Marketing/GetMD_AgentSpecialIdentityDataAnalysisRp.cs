using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMD_AgentSpecialIdentityDataAnalysisRp : BaseListRp {
        [DataMember]
        public List<GetMD_AgentSpecialIdentityDataAnalysisResult> wLst { get; set; }
    }
}