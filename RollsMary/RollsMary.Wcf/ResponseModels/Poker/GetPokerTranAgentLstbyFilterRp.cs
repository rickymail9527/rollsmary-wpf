using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstbyFilterRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranAgentLstbyFilterResult> wLst { get; set; }
    }
}