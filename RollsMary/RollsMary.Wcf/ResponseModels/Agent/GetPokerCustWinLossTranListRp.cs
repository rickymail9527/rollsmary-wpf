using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetPokerCustWinLossTranListRp : BaseListRp {

        [DataMember]
        public List<GetPokerCustWinLossTranListResult> wLst { get; set; }
    }
}