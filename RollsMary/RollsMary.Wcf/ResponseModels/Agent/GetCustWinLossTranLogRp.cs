using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetCustWinLossTranLogRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossTranLogResult> wLst { get; set; }
    }
}