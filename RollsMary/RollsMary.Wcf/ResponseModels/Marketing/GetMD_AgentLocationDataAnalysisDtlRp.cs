using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMD_AgentLocationDataAnalysisDtlRp : BaseListRp {
        [DataMember]
        public List<GetMD_AgentLocationDataAnalysisDtlResult> wLst { get; set; }
    }
}