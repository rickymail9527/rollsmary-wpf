using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstWithProvisionalbyFilterRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranAgentLstWithProvisionalbyFilterResult> wLst { get; set; }
    }
}
