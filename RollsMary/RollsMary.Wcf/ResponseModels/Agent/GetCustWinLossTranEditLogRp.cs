using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetCustWinLossTranEditLogRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossTranEditLogResult> wLst { get; set; }
    }
}