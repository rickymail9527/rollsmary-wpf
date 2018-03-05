using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetMD_AgentRollingAndWinLossRankRp:BaseListRp {
        [DataMember]
        public List<GetMD_AgentRollingAndWinLossRankResult> wLst { get; set; }
    }
}